# frozen_string_literal: true

require "test_helper"
require "json_schemer"
require "open3"
require "tmpdir"
require_relative "../../../rake/address_components/exporter"

# Conformance: the artifact this gem's data generates must match the published schema, be
# deterministic, and keep the invariants the schema cannot express. No artifact is committed;
# this test is what keeps the data and the contract from drifting.
class AddressComponentsExporterTest < Minitest::Test
  RELEASE = "2026-01-01"
  EXPORTER = File.expand_path("../../../rake/address_components/exporter.rb", __dir__)

  def setup
    @artifact ||= self.class.artifact
  end

  class << self
    def artifact
      @artifact ||= Worldwide::AddressComponents::Exporter.new(release: RELEASE).export
    end

    def schema
      @schema ||= JSONSchemer.schema(
        Pathname.new(File.join(Worldwide::Paths::GEM_ROOT, "schema", Worldwide::AddressComponents::SCHEMA_FILE)),
      )
    end
  end

  def test_artifact_validates_against_the_schema
    assert_empty(schema_errors(json_artifact))
  end

  def test_schema_is_version_1_0_0_and_accepts_later_minor_versions_only
    assert_equal("1.0.0", Worldwide::AddressComponents::SCHEMA_VERSION)
    assert_equal("Address Components #{Worldwide::AddressComponents::SCHEMA_VERSION}", self.class.schema.value["title"])

    ["1.0.0", "1.1.0", "1.12.3"].each do |version|
      assert_empty(schema_errors(json_artifact.merge("schemaVersion" => version)), version)
    end
    ["2.0.0", "0.5.0", "1.0", "1.01.0", "v1.0.0"].each do |version|
      refute_empty(schema_errors(json_artifact.merge("schemaVersion" => version)), version)
    end
  end

  def test_artifact_is_in_english_and_the_schema_accepts_any_language_tag
    assert_equal("en", @artifact[:locale])

    ["en", "fr", "pt-BR", "zh-Hant-TW", "yue"].each do |locale|
      assert_empty(schema_errors(json_artifact.merge("locale" => locale)), locale)
    end
    ["", "EN", "en_US", "english", "e"].each do |locale|
      refute_empty(schema_errors(json_artifact.merge("locale" => locale)), locale.inspect)
    end
  end

  def test_export_is_deterministic
    again = Worldwide::AddressComponents::Exporter.new(release: RELEASE).export

    assert_equal(Worldwide::AddressComponents.artifact_json(@artifact), Worldwide::AddressComponents.artifact_json(again))
  end

  def test_covers_every_non_deprecated_country_once
    codes = @artifact[:countries].map { |c| c[:code] }

    assert_equal(Worldwide::AddressComponents::Exporter.country_codes, codes)
    assert_equal(codes.uniq, codes)
    refute_includes(codes, "AN")
  end

  def test_structured_coverage_is_exactly_the_regions_with_a_structured_layout
    expected = Worldwide::Regions.all.select(&:country?).reject(&:deprecated?)
      .select { |r| r.format_structured && !r.format_structured.empty? }.map(&:iso_code).sort

    assert_equal(expected, @artifact[:countries].select { |c| c[:coverage] == "structured" }.map { |c| c[:code] })
    @artifact[:countries].each do |c|
      assert_equal(c[:coverage] == "structured", !c[:layouts][:edit][:structured].nil?, c[:code])
      assert_equal(c[:coverage] == "structured", !c[:layouts][:show][:structured].nil?, c[:code])
    end
  end

  def test_every_field_has_a_requirement_and_every_layout_key_is_a_field
    @artifact[:countries].each do |c|
      keys = c[:fields].map { |f| f[:key] }

      assert_equal(keys.uniq, keys, c[:code])
      c[:fields].each { |f| assert_includes(Worldwide::AddressComponents::REQUIREMENT_VALUES, f[:requirement], "#{c[:code]}.#{f[:key]}") }
      c[:layouts].each_value do |by_shape|
        by_shape.each_value do |rows|
          next if rows.nil?

          used = rows.flatten.grep(String)

          assert_equal(used.uniq, used, c[:code])
          assert_empty(used - keys, c[:code])
        end
      end
    end
  end

  def test_configurable_is_exactly_company_and_phone
    @artifact[:countries].each do |c|
      configurable = c[:fields].select { |f| f[:requirement] == "configurable" }.map { |f| f[:key] }.sort
      present = c[:fields].map { |f| f[:key] } & ["company", "phone"]

      assert_equal(present.sort, configurable, c[:code])
    end
  end

  def test_requirement_reads_region_data
    br = country("BR")

    assert_equal("required", field(br, "district")[:requirement])
    assert_equal("optional", field(br, "additionalInformation")[:requirement])
    assert_equal("optional", field(country("NZ"), "provinceCode")[:requirement])
    assert_equal("required", field(country("US"), "postalCode")[:requirement])
    assert_equal("configurable", field(country("US"), "company")[:requirement])
    assert_nil(field(country("HK"), "postalCode"))
  end

  def test_postal_code_is_a_field_exactly_where_the_country_uses_postal_codes
    @artifact[:countries].each do |c|
      assert_equal(Worldwide.region(code: c[:code]).has_zip?, !field(c, "postalCode").nil?, c[:code])
    end
  end

  def test_fixed_postal_codes_come_from_autofill_zip
    @artifact[:countries].each do |c|
      region = Worldwide.region(code: c[:code])
      postal_code = field(c, "postalCode")
      unless region.autofill_zip
        refute(postal_code&.key?(:fixedValue), c[:code])
        next
      end

      assert_equal(region.autofill_zip, postal_code[:fixedValue], c[:code])
      assert_equal(region.zip_required? ? "required" : "optional", postal_code[:requirement], c[:code])
    end
  end

  def test_fixed_cities_come_from_autofill_city_even_when_no_layout_uses_city
    @artifact[:countries].each do |c|
      region = Worldwide.region(code: c[:code])
      city = field(c, "city")
      unless region.autofill_city(locale: :en)
        refute(city&.key?(:fixedValue), c[:code])
        next
      end

      assert_equal(region.autofill_city(locale: :en), city[:fixedValue], c[:code])
      assert_equal(region.city_required? ? "required" : "optional", city[:requirement], c[:code])
    end

    gi = country("GI")

    refute_includes(gi[:layouts].values.flat_map(&:values).compact.flatten, "city")
    assert_equal({ key: "city", label: "City", kind: "standard", requirement: "optional", fixedValue: "Gibraltar" }, field(gi, "city"))
  end

  def test_fixed_values_in_gibraltar_and_singapore
    assert_equal(
      { key: "postalCode", label: "Postal code", kind: "standard", requirement: "required", fixedValue: "GX11 1AA" },
      field(country("GI"), "postalCode"),
    )
    sg = country("SG")

    assert_equal("Singapore", field(sg, "city")[:fixedValue])
    assert_equal("optional", field(sg, "city")[:requirement])
    refute(field(sg, "postalCode").key?(:fixedValue))
    refute(field(country("US"), "city").key?(:fixedValue))
  end

  def test_fixed_values_keep_the_requiredness_from_region_data
    region = Worldwide.region(code: "GI")
    region.stubs(:city_required?).returns(true)
    region.stubs(:zip_required?).returns(false)
    gi = Worldwide::AddressComponents::Exporter.new(release: RELEASE, countries: ["GI"]).export[:countries].first

    assert_equal({ requirement: "required", fixedValue: "Gibraltar" }, field(gi, "city").slice(:requirement, :fixedValue))
    assert_equal({ requirement: "optional", fixedValue: "GX11 1AA" }, field(gi, "postalCode").slice(:requirement, :fixedValue))
  end

  def test_labels_and_fixed_values_are_english_whatever_the_process_locale
    va = I18n.with_locale(:fr) do
      Worldwide::AddressComponents::Exporter.new(release: RELEASE, countries: ["VA"]).export[:countries].first
    end

    assert_equal({ label: "City", fixedValue: "Vatican City" }, field(va, "city").slice(:label, :fixedValue))
  end

  def test_province_labels_come_from_region_data
    assert_equal("State", field(country("US"), "provinceCode")[:label])
    assert_equal("State", field(country("BR"), "provinceCode")[:label])
    assert_equal("Neighborhood", field(country("BR"), "district")[:label])
  end

  # The schema allows unknown properties so that later minor versions validate. The exporter's own
  # output carries only the properties this version defines.
  def test_exported_objects_carry_only_known_properties
    assert_equal([:schemaVersion, :release, :locale, :countries], @artifact.keys)
    @artifact[:countries].each do |c|
      assert_equal([:code, :name, :coverage, :fields, :layouts], c.keys, c[:code])
      c[:fields].each do |f|
        assert_empty(f.keys - [:key, :label, :kind, :requirement, :fixedValue], "#{c[:code]}.#{f[:key]}")
      end
      assert_equal([:edit, :show], c[:layouts].keys, c[:code])
      c[:layouts].each do |mode, by_shape|
        assert_equal([:flat, :structured], by_shape.keys, "#{c[:code]}.#{mode}")
        by_shape.values.compact.flatten.grep(Hash).each do |element|
          assert_equal([:text], element.keys, "#{c[:code]}.#{mode}")
        end
      end
    end
  end

  def test_schema_accepts_unknown_properties_at_every_level
    data = json_artifact
    data["futureProperty"] = true
    jp = data["countries"].find { |c| c["code"] == "JP" }
    [jp, jp["fields"].first, jp["layouts"], jp["layouts"]["edit"], jp["layouts"]["show"]].each do |object|
      object["futureProperty"] = true
    end
    jp["layouts"]["show"]["flat"].flatten.grep(Hash).first["futureProperty"] = true

    assert_empty(schema_errors(data))
  end

  def test_schema_accepts_unknown_camel_case_field_keys
    data = json_artifact
    us = data["countries"].find { |c| c["code"] == "US" }
    us["fields"] << { "key" => "deliveryInstructions", "label" => "Delivery instructions", "kind" => "standard", "requirement" => "optional" }
    us["layouts"]["edit"]["flat"] << ["deliveryInstructions"]
    us["layouts"]["show"]["flat"] << ["deliveryInstructions"]

    assert_empty(schema_errors(data))

    ["", "FirstName", "first_name", "first-name", "1field", "__proto__"].each do |key|
      us["fields"].last["key"] = key

      refute_empty(schema_errors(data), key.inspect)
    end
  end

  def test_schema_keeps_requirement_kind_and_coverage_closed
    [["requirement", "contextual"], ["requirement", "hidden"], ["kind", "newKind"]].each do |property, value|
      data = json_artifact
      data["countries"].first["fields"].first[property] = value

      refute_empty(schema_errors(data), "#{property}: #{value}")
    end
    data = json_artifact
    data["countries"].first["coverage"] = "newCoverage"

    refute_empty(schema_errors(data))
  end

  def test_schema_requires_fixed_value_to_be_a_nonempty_string
    ["", nil, 123, false, []].each do |value|
      data = json_artifact
      field = data["countries"].find { |c| c["code"] == "GI" }["fields"].find { |f| f["key"] == "city" }
      field["fixedValue"] = value

      refute_empty(schema_errors(data), value.inspect)
    end
  end

  def test_schema_enforces_the_coverage_rule
    data = json_artifact
    data["countries"].find { |c| c["code"] == "BR" }["coverage"] = "flat"

    refute_empty(schema_errors(data), "flat with structured layouts")

    ["edit", "show"].each do |mode|
      data = json_artifact
      data["countries"].find { |c| c["code"] == "BR" }["layouts"][mode]["structured"] = nil

      refute_empty(schema_errors(data), "structured without a structured #{mode} layout")

      data = json_artifact
      us = data["countries"].find { |c| c["code"] == "US" }
      us["layouts"][mode]["structured"] = us["layouts"][mode]["flat"]

      refute_empty(schema_errors(data), "flat with a structured #{mode} layout")
    end

    data = json_artifact
    data["countries"].find { |c| c["code"] == "US" }["layouts"]["edit"].delete("structured")

    refute_empty(schema_errors(data), "structured key missing")
  end

  def test_show_rows_render_back_to_the_source_format_strings
    exporter = Worldwide::AddressComponents::Exporter.new(release: RELEASE)
    inverse = Worldwide::AddressComponents::TOKEN_TO_KEY.invert
    count = 0
    Worldwide::Regions.all.select(&:country?).reject(&:deprecated?).each do |region|
      [region.format["show"], region.format_structured["show"]].compact.reject(&:empty?).each do |source|
        rows = exporter.send(:show_rows, source)
        rendered = rows.map { |row| render_show_row(row, ->(key) { "{#{inverse.fetch(key, key)}}" }) }.join("_")

        assert_equal(source, rendered, region.iso_code)
        count += 1
      end
    end

    assert_equal(@artifact[:countries].sum { |c| c[:layouts][:show].values.compact.size }, count)
  end

  def test_show_render_rule_drops_empty_fields_and_rows_but_not_text_next_to_an_empty_field
    jp = country("JP")[:layouts][:show][:flat]
    uy = country("UY")[:layouts][:show][:flat]
    us = country("US")[:layouts][:show][:flat]
    city_row = us.find { |row| row.include?("city") }

    assert_equal("Japan 〒", render_show_row(jp.first, { "countryCode" => "Japan" }))
    assert_nil(render_show_row(jp.first, { "postalCode" => " " }))
    assert_equal("Yamada Taro様", render_show_row(jp.find { |row| row.include?("lastName") }, { "lastName" => "Yamada", "firstName" => "Taro" }))
    assert_equal("11000 Montevideo,", render_show_row(uy.find { |row| row.include?("city") }, { "postalCode" => "11000", "city" => "Montevideo" }))
    assert_equal("Ottawa ON", render_show_row(city_row, { "city" => " Ottawa", "provinceCode" => "ON", "postalCode" => " \t " }))
  end

  def test_only_japan_and_uruguay_carry_literal_text_in_show
    with_text = @artifact[:countries].select do |c|
      c[:layouts][:show].values.compact.flatten.any?(Hash)
    end

    assert_equal(["JP", "UY"], with_text.map { |c| c[:code] })
    jp = country("JP")[:layouts][:show][:flat]

    assert_equal(["countryCode", { text: " 〒" }, "postalCode"], jp.first)
    assert_equal(["lastName", "firstName", { text: "様" }], jp[5])
  end

  def test_show_can_list_a_field_edit_does_not_collect
    gi = country("GI")

    refute_includes(gi[:layouts][:edit][:flat].flatten, "postalCode")
    assert_includes(gi[:layouts][:show][:flat].flatten, "postalCode")
  end

  def test_rejects_unknown_tokens_and_rows_without_fields
    exporter = Worldwide::AddressComponents::Exporter.new(release: RELEASE)

    assert_raises(Worldwide::AddressComponents::LayoutError) { exporter.send(:edit_rows, "{firstName}{nope}") }
    assert_raises(Worldwide::AddressComponents::LayoutError) { exporter.send(:show_rows, "{firstName} {nope}") }
    assert_raises(Worldwide::AddressComponents::LayoutError) { exporter.send(:show_rows, "{firstName}_hello") }
  end

  def test_rejects_an_unknown_address_line_component
    Worldwide.region(code: "US").stubs(:address_line_components).returns([{ "name" => "buildingName", "required" => false }])

    error = assert_raises(Worldwide::AddressComponents::LayoutError) do
      Worldwide::AddressComponents::Exporter.new(release: RELEASE, countries: ["US"]).export
    end
    assert_match(/Unknown field token buildingName for US/, error.message)
  end

  def test_release_must_be_a_date
    assert_raises(ArgumentError) { Worldwide::AddressComponents::Exporter.new(release: "v1") }
    Worldwide::AddressComponents::Exporter.new(release: "2026-01-01.2")
  end

  def test_write_produces_artifact_manifest_and_schema_with_matching_digest
    Dir.mktmpdir do |dir|
      Worldwide::AddressComponents.write(dir, release: RELEASE, commit: "abc1234")
      artifact = File.read(File.join(dir, "address-components.json"))
      manifest = JSON.parse(File.read(File.join(dir, "manifest.json")))

      assert_equal(["address-components.json", "address-components.schema.json", "manifest.json"], Dir.children(dir).sort)
      assert_equal(
        {
          "schemaVersion" => "1.0.0",
          "release" => RELEASE,
          "sources" => { "worldwide" => { "version" => Worldwide::VERSION, "commit" => "abc1234" } },
          "artifact" => { "file" => "address-components.json", "sha256" => Digest::SHA256.hexdigest(artifact) },
        },
        manifest,
      )
    end
  end

  def test_exports_in_a_new_process_once_i18n_is_configured_without_loading_phonelib
    script = <<~RUBY
      require "worldwide"
      require #{EXPORTER.inspect}
      exporter = Worldwide::AddressComponents::Exporter.new(release: #{RELEASE.inspect})
      begin
        exporter.export
        abort "exported without I18n configured"
      rescue Worldwide::AddressComponents::ConfigurationError
      end
      Worldwide::Config.configure_i18n
      exported = exporter.export[:countries].map { |country| country[:code] }
      abort "exported \#{exported.size} countries" unless exported == Worldwide::AddressComponents::Exporter.country_codes
      abort "phonelib was loaded" if defined?(Phonelib)
    RUBY
    stdout, stderr, status = Open3.capture3(RbConfig.ruby, "-I", File.join(Worldwide::Paths::GEM_ROOT, "lib"), "-e", script)

    assert_predicate(status, :success?, "#{stdout}\n#{stderr}")
  end

  private

  def json_artifact
    JSON.parse(JSON.generate(@artifact))
  end

  def schema_errors(data)
    self.class.schema.validate(data).first(5).map { |e| "#{e["data_pointer"]}: #{e["type"]}" }
  end

  def country(code)
    @artifact[:countries].find { |c| c[:code] == code }
  end

  def field(country, key)
    country[:fields].find { |f| f[:key] == key }
  end

  # The render rule in the schema's showLayout description, applied the way a consumer would.
  # Returns nil for a dropped row.
  def render_show_row(row, values)
    value = values.respond_to?(:call) ? values : ->(key) { values[key] }
    kept = row.reject { |element| element.is_a?(String) && value.call(element).to_s.strip.empty? }
    return if kept.none?(String)

    kept.each_with_index.map do |element, i|
      next element[:text] if element.is_a?(Hash)

      (i > 0 && kept[i - 1].is_a?(String) ? " " : "") + value.call(element)
    end.join.strip
  end
end
