# frozen_string_literal: true

require "test_helper"

module Worldwide
  class RegionTest < ActiveSupport::TestCase
    test "#currency for Gabon and Cameroon is XAF while Senegal and XOF remain XOF" do
      assert_equal("XAF", Worldwide.region(code: "GA").currency.currency_code)
      assert_equal("XAF", Worldwide.region(code: "CM").currency.currency_code)
      assert_equal("XOF", Worldwide.region(code: "SN").currency.currency_code)
      assert_equal("XOF", Worldwide.currency(code: "XOF").currency_code)
    end

    test "#currency for Sierra Leone is the redenominated leone SLE, while SLL stays recognized" do
      assert_equal("SLE", Worldwide.region(code: "SL").currency.currency_code)
      assert_equal(925, Worldwide.currency(code: "SLE").numeric_code)
      assert_equal(694, Worldwide.currency(code: "SLL").numeric_code)
      assert_equal("SLE", Currencies.alpha_code_for(925))
    end

    test "#currency for Curaçao and Sint Maarten is XCG, while ANG stays recognized" do
      assert_equal("XCG", Worldwide.region(code: "CW").currency.currency_code)
      assert_equal("XCG", Worldwide.region(code: "SX").currency.currency_code)
      assert_equal(532, Worldwide.region(code: "CW").currency.numeric_code)
      assert_equal("ANG", Worldwide.currency(code: "ANG").currency_code)
    end

    test "#currency for Kiribati is the Australian dollar, as for Nauru and Tuvalu" do
      ["KI", "NR", "TV"].each do |code|
        currency = Worldwide.region(code: code).currency

        assert_equal("AUD", currency.currency_code)
        assert_equal(36, Currencies.numeric_code_for(currency.currency_code))
      end
    end

    test "#currency for Jersey is the pound sterling GBP, as for Guernsey and the Isle of Man" do
      ["JE", "GG", "IM"].each do |code|
        assert_equal("GBP", Worldwide.region(code: code).currency.currency_code, code)
        assert_equal(826, Worldwide.region(code: code).currency.numeric_code, code)
      end
    end

    test "#currency for São Tomé and Príncipe is the redenominated dobra STN, while STD stays recognized" do
      assert_equal("STN", Worldwide.region(code: "ST").currency.currency_code)
      assert_equal("STD", Worldwide.currency(code: "STD").currency_code)
    end

    test "#initialize with only iso_code" do
      region = Region.new(iso_code: "ZZ")

      assert_nil region.alpha_three
      assert_equal false, region.continent?
      assert_equal false, region.country?
      assert_equal false, region.deprecated?
      assert_equal false, region.has_zip?
      assert_equal "ZZ", region.iso_code
      assert_nil region.legacy_code
      assert_nil region.legacy_name
      assert_empty(region.format)
      assert_empty(region.format_extended)
      assert_empty(region.format_structured)
      assert_empty(region.name_alternates)
      assert_nil region.numeric_three
      assert_equal false, region.province?
      # short_name currently throws a NoMethodError because it's not yet implemented
      # assert_nil region.short_name
      assert_nil region.tax_name
      assert_equal 0, (region.tax_rate * 100).floor
    end

    test "#initialize with various parameters" do
      region = Region.new(
        alpha_three: "AUT",
        continent: false,
        country: true,
        deprecated: false,
        iso_code: "AT",
        legacy_code: "AT",
        legacy_name: "Austria",
        numeric_three: "040",
        province: false,
        short_name: "Austria",
        tax_name: "MwSt",
        tax_rate: 0.2,
      )

      assert_equal "AUT", region.alpha_three
      assert_equal false, region.continent?
      assert_equal true, region.country?
      assert_equal false, region.deprecated?
      assert_equal "AT", region.iso_code
      assert_equal "AT", region.legacy_code
      assert_equal "Austria", region.legacy_name
      assert_equal "040", region.numeric_three
      assert_equal false, region.province?
      # short_name currently throws a NoMethodError because it's not yet implemented
      # assert_equal "Austria", region.short_name
      assert_equal "MwSt", region.tax_name
      assert_equal 20, (region.tax_rate * 100).floor
    end

    test "#initialize sets expected default attributes" do
      region = Region.new(iso_code: "ZZ")

      assert_empty region.additional_address_fields
      assert_empty region.address_line_components
      assert_empty(region.combined_address_format)
      refute region.building_number_required
      refute region.building_number_may_be_in_address2
      assert_nil region.currency
      assert_nil region.flag
      assert_empty(region.format)
      assert_empty(region.format_extended)
      assert_empty region.name_alternates
      assert_nil region.group
      assert_nil region.group_name
      assert_empty region.languages
      assert_empty region.neighbours
      assert_nil region.partial_zip_regex
      assert_nil region.phone_number_prefix
      assert_nil region.priority
      assert_empty region.tags
      assert_nil region.timezone
      assert_empty(region.timezones)
      assert_nil region.unit_system
      assert_nil region.week_start_day
      refute region.zip_autofill_enabled
      assert_nil region.zip_example
      assert_empty region.zip_prefixes
      assert_nil region.zip_regex
      assert_nil region.example_address
      assert_nil region.example_city
      assert_nil region.example_city_zip
      assert_empty region.parents
      assert_empty region.zones
      assert_nil region.tax_name
      assert_equal 0, (region.tax_rate * 100).floor
    end

    test "#iso_3166_code_assigned? returns true for assigned country codes" do
      ["CA", "GB", "RO", "SH", "IR", "NO"].each do |code|
        region = Worldwide.region(code: code)

        assert_equal(code, region.iso_code)
        assert_predicate(region, :iso_3166_code_assigned?, code)
      end
    end

    test "#iso_3166_code_assigned? returns false for reserved, withdrawn, and user-assigned codes" do
      ["AC", "AN", "TA", "XK", "EU", "IC"].each do |code|
        region = Worldwide.region(code: code)

        assert_equal(code, region.iso_code)
        refute_predicate(region, :iso_3166_code_assigned?, code)
      end
    end

    test "#iso_3166_code_assigned? returns true for assigned codes on non-country regions" do
      ["AS", "PR", "AQ"].each do |code|
        region = Worldwide.region(code: code)

        assert_equal(code, region.iso_code)
        refute_predicate(region, :country?)
        assert_predicate(region, :iso_3166_code_assigned?, code)
      end
    end

    test "#iso_3166_code_assigned? returns false for California reached through the US region" do
      california = Worldwide.region(code: "US").zone(code: "CA")

      assert_equal("US-CA", california.iso_code)
      refute_predicate(california, :country?)
      refute_predicate(california, :iso_3166_code_assigned?)
    end

    test "#iso_3166_code_assigned? returns false for subdivisions, numeric regions, and unknown regions" do
      ["CA-ON", "001", "ZZ", "not-a-region"].each do |code|
        refute_predicate(Worldwide.region(code: code), :iso_3166_code_assigned?, code)
      end
    end

    test "#iso_3166_code_assigned? uses the resolved region code for alternate lookup formats" do
      ["ca", :ca, "CAN", "124"].each do |code|
        assert_predicate(Worldwide.region(code: code), :iso_3166_code_assigned?, code.inspect)
      end
    end

    test "#iso_3166_code_assigned? returns false for an unassigned code on a constructed country" do
      region = Region.new(iso_code: "XX", country: true)

      refute_predicate(region, :iso_3166_code_assigned?)
    end

    test "#short_name returns values as expected" do
      data = {
        "AU-NSW": "NSW",
        "CA-ON": "ON",
        "GB-ENG": "England",
        "RO-B": "Bucharest",
        "US-NY": "NY",
      }

      data.each do |code, expected|
        actual = Worldwide.region(code: code).short_name

        assert_equal expected, actual, "code #{code.inspect}"
      end
    end

    test "#add_zone adds a child region (zone)" do
      region = Region.new(iso_code: "XA")
      zone = Region.new(iso_code: "XB")

      region.add_zone(zone)

      assert_includes zone.parents, region
      assert_equal [zone], region.zones
      assert_equal zone, region.zone(code: "XB")
    end

    test "#zone can look up a zone by name" do
      legacy_name = "Prince Edward Island"
      scenarios = {
        en: "Prince Edward Island",
        fr: "Île-du-Prince-Édouard",
        ja: "プリンスエドワードアイランド州",
      }

      ca = Worldwide.region(code: "CA")

      scenarios.each do |locale, localized_name|
        I18n.with_locale(locale) do
          assert_equal "CA-PE", ca.zone(name: localized_name).iso_code, "locale #{locale} name #{localized_name}"
          assert_equal "CA-PE", ca.zone(name: legacy_name).iso_code, "locale #{locale} name #{legacy_name}"
        end
      end
    end

    test "#zone can look up a zone by its alternate names" do
      ["Baleares", "Illes Balears", "Islas Baleares"].each do |name|
        assert_equal "ES-PM", Worldwide.region(code: "ES").zone(name: name).iso_code
      end
    end

    test "#zone looks up Kerala by either name" do
      india = Worldwide.region(code: "IN")

      ["Kerala", "Keralam"].each do |name|
        zone = india.zone(name:)

        assert_equal "IN-KL", zone&.iso_code, name
        assert_equal "Kerala", zone.legacy_name, name
      end
    end

    test "#zone can look up Malaysian zones by their alternate names" do
      my = Worldwide.region(code: "MY")

      {
        "Johor Darul Ta'zim" => "MY-01",
        "Kedah Darul Aman" => "MY-02",
        "Kelantan Darul Naim" => "MY-03",
        "Malacca" => "MY-04",
        "Negri Sembilan" => "MY-05",
        "Pahang Darul Makmur" => "MY-06",
        "Pulau Pinang" => "MY-07",
        "Perak Darul Ridzuan" => "MY-08",
        "Perlis Indera Kayangan" => "MY-09",
        "Selangor Darul Ehsan" => "MY-10",
        "Terengganu Darul Iman" => "MY-11",
        "Wilayah Persekutuan Kuala Lumpur" => "MY-14",
        "Federal Territory of Kuala Lumpur" => "MY-14",
        "WP Kuala Lumpur" => "MY-14",
        "Labuan Federal Territory" => "MY-15",
        "Wilayah Persekutuan Labuan" => "MY-15",
        "W.P. Labuan" => "MY-15",
        "Wilayah Persekutuan Putrajaya" => "MY-16",
        "Federal Territory of Putrajaya" => "MY-16",
      }.each do |name, iso_code|
        assert_equal iso_code, my.zone(name: name).iso_code, "name #{name}"
      end
    end

    test "#zone can look up a zone by CLDR code" do
      zone = Worldwide.region(code: "MY").zone(code: "my14")

      assert_not_nil zone
      assert_equal "MY-14", zone.iso_code
    end

    test "#zone can look up a zone by zip" do
      zone = Worldwide.region(code: "CA").zone(zip: "V6B 4A2")

      assert_not_nil zone
      assert_equal "CA-BC", zone.iso_code
    end

    test "#zone cannot look up a zone by partial zip if country shows provinces" do
      zone = Worldwide.region(code: "CA").zone(zip: "V6B") # Canada does not hide provinces

      assert_equal Worldwide.unknown_region, zone
    end

    test "#zone can look up a zone by partial zip if country hides provinces" do
      zone = Worldwide.region(code: "GB").zone(zip: "SW1") # UK hides provinces

      assert_equal "GB-ENG", zone.iso_code
    end

    test "#zone can look up zones that go by iso_code" do
      [
        ["MX", "AGU", "MXAGU", "MX-AGU", "Aguascalientes"],
        ["JP", "01", "JP01", "JP-01", "Hokkaidō"],
        ["KR", "26", "KR26", "KR-26", "Busan"],
        ["PE", "AMA", "PEAMA", "PE-AMA", "Amazonas"],
      ].each do |country_code, zone_code, cldr_code, iso_code, expected_name|
        country = Worldwide.region(code: country_code)

        assert_equal expected_name, country.zone(code: zone_code).legacy_name
        assert_equal expected_name, country.zone(code: cldr_code).legacy_name
        assert_equal expected_name, country.zone(code: iso_code).legacy_name
      end
    end

    test "#zone raises when both code and name are provided" do
      ca = Worldwide.region(code: "CA")

      assert_raises ArgumentError do
        ca.zone(code: "PE", name: "Prince Edward Island")
      end
    end

    test "#zone can look up territories using alternate code formats" do
      [
        ["US", "PR", "USPR", "US-PR", "Puerto Rico"],
        ["FR", "BL", "FRBL", "FR-BL", "Saint Barthélemy"],
      ].each do |country_code, zone_code, cldr_code, iso_code, expected_name|
        country = Worldwide.region(code: country_code)

        assert_equal expected_name, country.zone(code: zone_code).legacy_name
        assert_equal expected_name, country.zone(code: cldr_code).legacy_name
        assert_equal expected_name, country.zone(code: iso_code).legacy_name
      end
    end

    test "#zone can look up a zone by alternate code" do
      assert_equal "CA-QC", Worldwide.region(code: "CA").zone(code: "PQ").iso_code
      assert_equal "MX-CMX", Worldwide.region(code: "MX").zone(code: "CDMX").iso_code
      assert_equal "SU", Worldwide.region(code: "IT").zone(code: "CI").legacy_code
    end

    test "#zone raises when both name and zip are provided" do
      ca = Worldwide.region(code: "CA")

      assert_raises ArgumentError do
        ca.zone(name: "Ontario", zip: "M5W 1E6")
      end
    end

    test "#zone raises when both code and zip are provided" do
      ca = Worldwide.region(code: "CA")

      assert_raises ArgumentError do
        ca.zone(code: "ON", zip: "M5W 1E6")
      end
    end

    test "#zone raises when all three of code, name and zip are provided" do
      ca = Worldwide.region(code: "CA")

      assert_raises ArgumentError do
        ca.zone(code: "ON", name: "Ontario", zip: "M5W 1E6")
      end
    end

    test "#zone raises when neither code nor name nor zip is provided" do
      ca = Worldwide.region(code: "CA")

      assert_raises ArgumentError do
        ca.zone
      end
    end

    test "#region can be constructed with various code formats" do
      ["CA", "ca", :ca, :CA, "124", 124].each do |code|
        region = Worldwide.region(code: code)

        context = "Region constructed with code: #{code.inspect}"

        assert_not_nil region, context
        assert_equal "CA", region.iso_code, context
        I18n.with_locale("en-US") { assert_equal "Canada", region.full_name }
        I18n.with_locale("ja") { assert_equal "カナダ", region.full_name }
      end
    end

    test "#full_name identifies Chile's Metropolitan Region in Spanish" do
      region = Worldwide.region(code: "CL").zone(code: "RM")

      assert_equal "Región Metropolitana de Santiago", region.full_name(locale: :es)
      assert_equal "Región Metropolitana de Santiago", region.full_name(locale: :"es-CL")
      assert_equal "Santiago Metropolitan", region.full_name(locale: :en)
    end

    test "#full_name gives plain Spanish names for the provinces of Costa Rica" do
      costa_rica = Worldwide.region(code: "CR")
      expected = ["Alajuela", "Cartago", "Guanacaste", "Heredia", "Limón", "Puntarenas", "San José"]

      assert_equal expected, costa_rica.zones.map { |zone| zone.full_name(locale: :es) }
      assert_equal expected, costa_rica.zones.map { |zone| zone.full_name(locale: :"es-CR") }
    end

    test "#full_name gives plain Catalan names for the provinces of Spain" do
      spain = Worldwide.region(code: "ES")

      spain.zones.each do |zone|
        assert_no_match(/província|²/i, zone.full_name(locale: :ca), zone.iso_code)
      end
      assert_equal "Alacant", spain.zone(code: "A").full_name(locale: :ca)
      assert_equal "Illes Balears", spain.zone(code: "PM").full_name(locale: :ca)
      assert_equal "La Corunya", spain.zone(code: "C").full_name(locale: :ca)
    end

    test "#full_name falls back to legacy_name when CLDR has no name available" do
      dummy = Worldwide::Region.new(
        legacy_name: "Legacy name",
        cldr_code: "x@",
        iso_code: "X@", # does not exist
      )

      assert_equal "Legacy name", dummy.full_name
    end

    test "#autofill_zip returns values as expected" do
      {
        ac: "ASCN 1ZZ",
        ai: "AI-2640",
        cc: "6799",
        cx: "6798",
        fk: "FIQQ 1ZZ",
        gi: "GX11 1AA",
        gs: "SIQQ 1ZZ",
        nf: "2899",
        nr: "NRU68",
        nu: "9974",
        pn: "PCRN 1ZZ",
        sh: "STHL 1ZZ",
        ta: "TDCU 1ZZ",
        tc: "TKCA 1ZZ",
        va: "00120",
      }.each do |country_code, expected|
        assert_equal expected, Worldwide.region(code: country_code).autofill_zip
      end
    end

    test "#autofill_zip returns nil when no autofill is expected" do
      [:ad, :ca, :de, :es, :fr, :it, :nl, :us, :ve].each do |country_code|
        assert_nil Worldwide.region(code: country_code).autofill_zip
      end
    end

    test "#autofill_city returns nil when no autofill is expected" do
      [:ca, :de, :es, :fr, :it, :nl, :us, :ve].each do |country_code|
        assert_nil Worldwide.region(code: country_code).autofill_city
      end
    end

    test "#autofill_city returns values as expected" do
      [
        [:en, :sg, "Singapore"],
        [:fr, :sg, "Singapour"],
        [:ja, :sg, "シンガポール"],
        [:"zh-CN", :sg, "新加坡"],
        [:en, :gi, "Gibraltar"],
        [:en, :gs, "Grytviken"],
        [:en, :pn, "Adamstown"],
        [:en, :ta, "Edinburgh of the Seven Seas"],
        [:en, :va, "Vatican City"],
      ].each do |locale, country_code, expected|
        I18n.with_locale(locale) do
          assert_equal expected, Worldwide.region(code: country_code).autofill_city(locale: locale), "autofill in #{locale}"
        end
      end
    end

    test "#city_required? returns values as expected" do
      city_not_required_countries = [:gi, :gs, :pn, :sg, :ta, :va]
      city_required_countries = [:ca, :us, :gb]

      city_not_required_countries.each do |country_code|
        refute_predicate Worldwide.region(code: country_code), :city_required?
      end

      city_required_countries.each do |country_code|
        assert_predicate Worldwide.region(code: country_code), :city_required?
      end
    end

    test "#street_name_required? returns values as expected" do
      street_name_not_required_countries = [:ca, :us, :id]
      street_name_required_countries = [:nl, :be, :br, :cl, :es]

      street_name_not_required_countries.each do |country_code|
        assert_equal false, Worldwide.region(code: country_code).street_name_required?
      end

      street_name_required_countries.each do |country_code|
        assert_predicate Worldwide.region(code: country_code), :street_name_required?
      end
    end

    test "#street_number_required? returns values as expected" do
      street_number_not_required_countries = [:ca, :cl, :us, :id]
      street_number_required_countries = [:be, :br, :il, :mx, :nl, :es]

      street_number_not_required_countries.each do |country_code|
        assert_equal false, Worldwide.region(code: country_code).street_number_required?
      end

      street_number_required_countries.each do |country_code|
        assert_predicate Worldwide.region(code: country_code), :street_number_required?
      end
    end

    test "#zip_type returns values as expected" do
      {
        "US" => "NUMERIC_AND_PUNCTUATION",
        "CA" => "ALPHANUMERIC",
        "CH" => "NUMERIC",
      }.each do |country_code, expected|
        assert_equal expected, Worldwide.region(code: country_code).zip_type
      end
    end

    test "#zip_example follows the format of the UPU addressing sheet" do
      {
        "BR" => "22290-175",
        "EG" => "3759914",
        "PE" => "15074",
        "SV" => "1101",
        "TZ" => "11101",
        "VN" => "11517",
      }.each do |country_code, expected|
        region = Worldwide.region(code: country_code)

        assert_equal expected, region.zip_example
        assert_equal expected, Zip.normalize(country_code: country_code, zip: region.zip_example)
      end
    end

    test "#example_address of El Salvador has a 4-digit zip without the CP prefix" do
      assert_equal "1101", Worldwide.region(code: "SV").example_address["zip"]
    end

    test "#zip_type is NUMERIC for the digit-only examples of Peru and El Salvador" do
      assert_equal "NUMERIC", Worldwide.region(code: "PE").zip_type
      assert_equal "NUMERIC", Worldwide.region(code: "SV").zip_type
    end

    test "#zip_type returns nil when no zip example is set" do
      assert_nil Worldwide.region(code: "HK").zip_type
    end

    test "#zip_requirement returns zip requirement" do
      assert_equal "required", Worldwide.region(code: "CN").zip_requirement # set as required
      assert_equal "recommended", Worldwide.region(code: "AM").zip_requirement # set as recommended
      assert_equal "optional", Worldwide.region(code: "AF").zip_requirement # set as optional
      assert_equal "required", Worldwide.region(code: "AC").zip_requirement # not set but has potal code regex
      assert_equal "optional", Worldwide.region(code: "TZ").zip_requirement # not set
    end

    test "#has_cities? returns values as expected" do
      assert_predicate(Worldwide.region(code: "CA"), :has_cities?)
      refute_predicate(Worldwide.region(code: "SG"), :has_cities?)
    end

    test "#neighborhood_required? returns values as expected" do
      neighborhood_not_required_countries = [:ca, :cl, :mx, :id]
      neighborhood_required_countries = [:ph, :vn, :tr]

      neighborhood_not_required_countries.each do |country_code|
        assert_equal false, Worldwide.region(code: country_code).neighborhood_required?
      end

      neighborhood_required_countries.each do |country_code|
        assert_predicate Worldwide.region(code: country_code), :neighborhood_required?
      end
    end

    test "#format_structured returns the structured layout for regions that define one" do
      br = Worldwide.region(code: "BR")

      assert_equal(
        "{country}_{firstName}{lastName}_{company}_{zip}_{streetName}{streetNumber}_{line2}{district}_{city}{province}_{phone}",
        br.format_structured["edit"],
      )
      assert_equal(
        "{firstName} {lastName}_{company}_{streetName} {streetNumber}_{line2} {district}_{zip} {city} {province}_{country}_{phone}",
        br.format_structured["show"],
      )
    end

    test "#format_structured is empty for regions without a structured layout" do
      [:ca, :de, :hk, :mx, :us].each do |country_code|
        assert_empty Worldwide.region(code: country_code).format_structured, "#{country_code} should have no format_structured"
      end
    end

    test "#address_line_components returns the declared components" do
      assert_equal(
        [
          { "name" => "streetName", "required" => true },
          { "name" => "streetNumber", "required" => true },
          { "name" => "line2" },
          { "name" => "district", "required" => true },
        ],
        Worldwide.region(code: "BR").address_line_components,
      )
      assert_equal(
        [{ "name" => "line2" }, { "name" => "district", "required" => true }],
        Worldwide.region(code: "KW").address_line_components,
      )
      assert_empty Worldwide.region(code: "CA").address_line_components
      assert_empty Worldwide.region(code: "HK").address_line_components
    end

    test "#associated_country returns the expected country" do
      {
        ca: "CA",
        gb: "GB",
        ic: "ES",
        pr: "US",
        sh: "SH",
        us: "US",
      }.each do |region_code, expected_country|
        assert_equal expected_country, Worldwide.region(code: region_code).associated_country.iso_code
      end
    end

    test "#associated_continent returns the expected continent" do
      [
        # Canada
        [:ca, "North America"],
        # Ontario is a province of Canada, which is in North America
        ["CA-ON", "North America"],
        # Tokyo is a province of Japan, which is in Asia
        ["JP-13", "Asia"],
        # North America itself
        ["003", "North America"],
        # Puerto Rico is a territory of the US, which is in North America too
        ["US-PR", "North America"],
        # Bermuda is a territory of the UK, which is in Europe, but it lies in North America
        ["GB-BM", "North America"],
        # French Polynesia is a territory of France, which is in Europe, but it lies in Oceania
        ["FR-PF", "Oceania"],
      ].each do |region_code, expected_continent|
        assert_equal expected_continent, Worldwide.region(code: region_code).associated_continent.full_name
      end
    end

    test "#associated_continent returns nil for world region" do
      assert_nil Worldwide.region(code: "001").associated_continent
    end

    test "#name_alternates returns values as expected" do
      {
        cz: ["Czechia"],
        sz: ["Swaziland"],
        us: ["United States of America"],
        ca: [],
      }.each do |region_code, expected_alternates|
        assert_equal expected_alternates, Worldwide.region(code: region_code).name_alternates
      end
    end

    test "#name_alternates returns values as expected on zones" do
      [
        [:th, "TH-10", ["Krung Thep Maha Nakhon"]],
        [:jp, "JP-01", ["Hokkaido Prefecture", "北海道"]],
        [:ca, "ON", []],
      ].each do |region_code, zone_code, expected_alternates|
        assert_equal expected_alternates, Worldwide.region(code: region_code).zone(code: zone_code).name_alternates
      end
    end

    test "#building_number_required returns values as expected" do
      [
        [:ca, true],
        [:in, false],
        [:pk, false],
        [:de, true],
        [:us, true],
      ].each do |region_code, expected_value|
        assert_equal expected_value, Worldwide.region(code: region_code).building_number_required
      end
    end

    test "#building_number_may_be_in_address2 returns values as expected" do
      [
        [:ca, false],
        [:de, true],
        [:jp, true],
        [:us, false],
      ].each do |region_code, expected_value|
        assert_equal expected_value, Worldwide.region(code: region_code).building_number_may_be_in_address2
      end
    end

    test "#combined_address_format returns values as expected" do
      [
        [:us, {}],
        [:il, {
          "default" => {
            "address1" => [{ "key" => "streetNumber" }, { "key" => "streetName", "decorator" => " " }],
          },
        },],
        [:br, {
          "default" => {
            "address1" => [{ "key" => "streetName" }, { "key" => "streetNumber", "decorator" => ", " }],
            "address2" => [{ "key" => "line2" }, { "key" => "neighborhood", "decorator" => ", " }],
          },
        },],
        [:cl, {
          "default" => {
            "address1" => [{ "key" => "streetName" }, { "key" => "streetNumber", "decorator" => " " }],
            "address2" => [{ "key" => "line2" }, { "key" => "neighborhood", "decorator" => " " }],
          },
        },],
        [:id, {
          "default" => {
            "address2" => [{ "key" => "line2" }, { "key" => "neighborhood", "decorator" => ", " }],
          },
        },],
        [:tw, {
          "default" => {
            "address2" => [{ "key" => "line2" }, { "key" => "neighborhood" }],
          },
          "Latin" => {
            "address2" => [{ "key" => "line2" }, { "key" => "neighborhood", "decorator" => ", " }],
          },
        },],
      ].each do |region_code, expected_value|
        assert_equal expected_value, Worldwide.region(code: region_code).combined_address_format
      end
    end

    test "#additional_address_fields returns values as expected" do
      [
        [:us, []],
        [:br, [{ "name" => "streetName", "required" => true }, { "name" => "streetNumber", "required" => true }, { "name" => "line2" }, { "name" => "neighborhood", "required" => true }]],
        [:be, [{ "name" => "streetName", "required" => true }, { "name" => "streetNumber", "required" => true }]],
        [:id, [{ "name" => "line2" }, { "name" => "neighborhood" }]],
        [:tr, [{ "name" => "line2" }, { "name" => "neighborhood", "required" => true }]],
      ].each do |region_code, expected_value|
        assert_equal expected_value, Worldwide.region(code: region_code).additional_address_fields
      end
    end

    test "#address1_regex returns values as expected" do
      [
        [:us, []],
        [:nl, ["^(?<streetName>(?:\\d+[a-z]+\\s)?[^\\d]+)\\s(?<streetNumber>\\d+(?:-[A-Za-z0-9]+)?(?: ?[A-Za-z])?)$"]],
        [:be, ["^(?<streetName>[^\\d,]+),? (?<streetNumber>\\d+(?:-\\d+)?(?: ?[A-Za-z])?)$", "^(?<streetNumber>\\d+(?:-\\d+)?(?: ?[A-Za-z])?),? (?<streetName>[^\\d,]+)$"]],
      ].each do |region_code, expected_value|
        assert_equal expected_value, Worldwide.region(code: region_code).address1_regex
      end
    end

    test "#tax_inclusive returns the configured value or false" do
      assert Worldwide.region(code: "AD").tax_inclusive
      refute Worldwide.region(code: "CA").tax_inclusive
    end

    test "#example_city returns values as expected" do
      assert_equal "Los Angeles", Worldwide.region(code: "US").zone(code: "CA").example_city
    end

    test "#example_city_zip returns values as expected" do
      assert_equal "90011", Worldwide.region(code: "US").zone(code: "CA").example_city_zip
    end

    test "#priority returns values as expected" do
      assert_equal 47, Worldwide.region(code: "JP").zone(code: "JP-01").priority
    end

    test "#tax_type returns values as expected" do
      assert_equal "harmonized", Worldwide.region(code: "CA").zone(code: "ON").tax_type
    end

    test "#tax_name returns values as expected" do
      assert_equal "HST", Worldwide.region(code: "CA").zone(code: "ON").tax_name
    end

    test "#tax_rate of Switzerland and Liechtenstein is their standard VAT rate since 2024" do
      assert_in_delta(0.081, Worldwide.region(code: "CH").tax_rate)
      assert_in_delta(0.081, Worldwide.region(code: "LI").tax_rate)
    end

    test "#tax_rate returns values as expected" do
      assert_in_delta(0.13, Worldwide.region(code: "CA").zone(code: "ON").tax_rate)
      assert_in_delta(0.14, Worldwide.region(code: "CA").zone(code: "NS").tax_rate)
    end

    test "#tax_rate of Estonia and Slovakia is their standard VAT rate since 2025" do
      assert_in_delta(0.24, Worldwide.region(code: "EE").tax_rate)
      assert_in_delta(0.23, Worldwide.region(code: "SK").tax_rate)
    end

    test "#ignore_provinces returns values as expected" do
      assert Worldwide.region(code: "GB").ignore_provinces
      refute Worldwide.region(code: "CA").ignore_provinces
    end

    test "#hide_provinces_from_addresses returns values as expected" do
      assert Worldwide.region(code: "GB").hide_provinces_from_addresses
      refute Worldwide.region(code: "CA").hide_provinces_from_addresses
    end

    test "#province_optional returns values as expected" do
      assert Worldwide.region(code: "NZ").province_optional
      refute Worldwide.region(code: "CA").province_optional
    end

    test "#has_zip_prefixes? returns values as expected" do
      refute_predicate Worldwide.region(code: "FR"), :has_zip_prefixes? # no zones
      refute_predicate Worldwide.region(code: "AR"), :has_zip_prefixes? # zones but no prefixes
      assert_predicate Worldwide.region(code: "US"), :has_zip_prefixes? # zones and prefixes
      assert_predicate Worldwide.region(code: "IE"), :has_zip_prefixes? # zones and prefixes
    end

    test "#has_provinces? returns true when region has provinces and they are not hidden from addresses" do
      assert_predicate Worldwide.region(code: "CA"), :has_provinces?
    end

    test "#has_provinces? returns false when region has provinces but they are hidden from addresses" do
      refute_predicate Worldwide.region(code: "GB"), :has_provinces?
    end

    test "#has_provinces? returns false when region has no provinces" do
      refute_predicate Worldwide.region(code: "AD"), :has_provinces?
    end
  end
end
