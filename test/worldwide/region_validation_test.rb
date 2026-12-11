# frozen_string_literal: true

require "test_helper"

module Worldwide
  class RegionValidationTest < ActiveSupport::TestCase
    setup do
      @mappings = Dir.glob("test/lib/zips/*").map do |file|
        country = File.basename(file, ".*")
        [country, YAML.safe_load_file(file)]
      end.to_h
    end

    test "validity of valid zips in countries where we don't have province-specific zip prefixes" do
      [
        [:BR, :BA, "41150-100"],
        [:ID, :KS, "70114"],
      ].each do |country_code, province_code, zip|
        assert_equal(
          true,
          Worldwide.region(code: country_code).valid_zip?(zip),
          "Expected zip #{zip.inspect} to be valid for country #{country_code}",
        )
        assert_equal(
          true,
          Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip),
          "Expected zip #{zip.inspect} to be valid for province #{country_code}-#{province_code}",
        )
      end
    end

    test "validity of regex-invalid zips in countries where we don't have province-specify zip prefixes" do
      [
        [:BR, :BA, "411500-100"],
        [:BR, :BA, "4115-100"],
        [:ID, :KS, "701144"],
        [:ID, :KS, "7011"],
      ].each do |country_code, province_code, zip|
        assert_equal(
          false,
          Worldwide.region(code: country_code).valid_zip?(zip),
          "Expected zip #{zip.inspect} NOT to be valid for country #{country_code}.",
        )
        assert_equal(
          false,
          Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip),
          "Expected zip #{zip.inspect} NOT to be valid for province #{country_code}-#{province_code}.",
        )
      end
    end

    test "validity of valid zips in countries where we do have province-specific zip prefixes" do
      [
        [:CA, :NL, "A1A 1A1"],
        [:CA, :ON, "K1A 1A1"],
        [:CA, :ON, "M5W 1E6"],
        [:CA, :MB, "R2N 2X6"],
        [:CA, :BC, "V6B 4A2"],
        [:CA, :NU, "X0A 0H0"],
        [:CA, :NT, "X1A 1N5"],
        [:GB, :ENG, "SW1A 1AA"],
        [:GB, :SCT, "EH99 1SP"],
        [:GB, :WLS, "CF10 5HB"],
        [:GB, :NIR, "BT3 9EP"],
        [:US, :MA, "02128"],
        [:US, :NY, "10018"],
        [:US, :CA, "90210"],
        [:US, :PR, "00901"],
        [:IE, :D, "D02 AF30"],
        [:IE, :CO, "T12 AB34"],
        [:IE, :G, "H91 AB12"],
        [:IE, :KY, "V92 XY12"],
      ].each do |country_code, province_code, zip|
        assert_equal true, Worldwide.region(code: country_code).valid_zip?(zip)
        assert_equal true, Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip)
      end
    end

    test "validity of regex-invalid zips in countries where we do have province-specific zip prefixes" do
      [
        [:CA, :NL, "Q1Q 1A1"],
        [:CA, :ON, "Z1Z 1Z1"],
        [:CA, :BC, "90210"],
        [:GB, :ENG, "ZZ1 0ZZ"],
        [:GB, :SCT, "QQ1 1QQ"],
        [:US, :MA, "2128"],
        [:US, :NY, "100018"],
        [:US, :CA, "902210"],
        [:US, :PR, "006000"],
      ].each do |country_code, province_code, zip|
        assert_equal false, Worldwide.region(code: country_code).valid_zip?(zip)
        assert_equal false, Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip)
      end
    end

    test "validity of regex-valid but wrong-zone zips where we have prefixes" do
      [
        [:CA, :ON, "A1A 1A1"],
        [:CA, :NL, "K1A 1A1"],
        [:CA, :BC, "R2N 2X6"],
        [:CA, :NT, "X0A 0H0"],
        [:GB, :SCT, "SW1A 1AA"],
        [:GB, :ENG, "EH99 1SP"],
        [:GB, :NIR, "CF10 5HB"],
        [:GB, :WLS, "BT3 9EP"],
        [:US, :NH, "02128"],
        [:US, :MA, "10018"],
        [:US, :OR, "90210"],
        [:US, :PR, "00899"],
        [:IE, :CO, "D02 AF30"],
        [:IE, :D, "T12 AB34"],
        [:IE, :KY, "H91 AB12"],
      ].each do |country_code, province_code, zip|
        assert_equal true, Worldwide.region(code: country_code).valid_zip?(zip)
        assert_equal false, Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip)
      end
    end

    test "validity of zips whose prefix crosses a province boundary" do
      [
        # 42223 (Fort Campbell) straddles the KY/TN border
        [:US, [:KY, :TN], "42223"],
        # Eircode routing key H16 (Cootehill) serves addresses in both Cavan and Monaghan
        [:IE, [:CN, :MN], "H16 A440"],
        # Eircode routing key A81 (Carrickmacross) serves addresses in both Monaghan and Cavan
        [:IE, [:MN, :CN], "A81 AB12"],
        # The Longford/Leitrim border splits both routing keys: N41 (Carrick-on-Shannon)
        # covers the Bornacoola townlands in Co. Longford, and N39 (Longford) covers the
        # Cloone townlands in Co. Leitrim
        [:IE, [:LM, :LD], "N41 F224"],
        [:IE, [:LD, :LM], "N39 WN23"],
      ].each do |country_code, province_codes, zip|
        assert_equal(
          true,
          Worldwide.region(code: country_code).valid_zip?(zip),
          "Expected zip #{zip.inspect} to be valid for country #{country_code}",
        )

        province_codes.each do |province_code|
          assert_equal(
            true,
            Worldwide.region(code: country_code).zone(code: province_code).valid_zip?(zip),
            "Expected cross-border zip #{zip.inspect} to be valid for province #{country_code}-#{province_code}",
          )
        end
      end
    end

    # Eircode routing key N91 (Mullingar) is a Westmeath routing key, but it also serves addresses in parts
    # of County Meath on the Westmeath border, around Kinnegad. "N91 X2Y3" is a made-up Eircode.
    test "an N91 Eircode is valid for Westmeath and for Meath" do
      ["WH", "MH"].each do |zone_code|
        zone = Worldwide.region(code: "IE").zone(code: zone_code)

        assert zone.valid_zip?("N91 X2Y3"), "Expected N91 X2Y3 to be valid for IE-#{zone_code}"
        assert zone.valid_zone_zip?("N91 X2Y3"), "Expected N91 X2Y3 to be a valid zone zip for IE-#{zone_code}"
        assert zone.valid_zip?("N91", partial_match: true), "Expected N91 to be a valid partial zip for IE-#{zone_code}"
      end
    end

    test "an N91 Eircode is invalid for a county that N91 does not serve" do
      ["CO", "KE"].each do |zone_code|
        zone = Worldwide.region(code: "IE").zone(code: zone_code)

        refute zone.valid_zip?("N91 X2Y3"), "Expected N91 X2Y3 to be invalid for IE-#{zone_code}"
        refute zone.valid_zone_zip?("N91 X2Y3"), "Expected N91 X2Y3 to be an invalid zone zip for IE-#{zone_code}"
      end
    end

    test "an N91 Eircode infers Westmeath" do
      ["N91 X2Y3", "N91X2Y3", "n91 x2y3"].each do |zip|
        assert_equal "WH", Worldwide.region(code: "IE").zone(zip: zip).legacy_code, "Expected #{zip.inspect} to infer IE-WH"
      end
    end

    test "an N91 Eircode normalizes with or without the space" do
      ["N91 X2Y3", "N91X2Y3", "n91x2y3", " n91 x2y3 "].each do |zip|
        assert_equal "N91 X2Y3", Zip.normalize(country_code: "IE", zip: zip), "Expected #{zip.inspect} to normalize"
      end
    end

    test "an address with an N91 Eircode has no postal code error in Westmeath or Meath, but has one in Cork" do
      ["WH", "MH"].each do |province_code|
        address = Worldwide.address(
          address1: "1 Main Street",
          city: "Example",
          country_code: "IE",
          province_code: province_code,
          zip: "n91x2y3",
        )

        assert_empty address.errors.select { |field, _| field == :zip }, "Expected no zip error for IE-#{province_code}"
      end

      address = Worldwide.address(
        address1: "1 Main Street",
        city: "Example",
        country_code: "IE",
        province_code: "CO",
        zip: "N91 X2Y3",
      )

      assert_includes address.errors, [:zip, :invalid_for_country_and_province]
    end

    test "#valid_zip? with valid partial postal codes" do
      [
        [:CA, "T1Y"],
        [:CA, "V5T"],
        [:CA, "R3B"],
        [:CA, "X0E"],
        [:GB, "BF1"],
        [:GB, "sw1"],
        [:GB, "BT30"],
        [:GB, "AB99"],
        [:GB, "Cf3"],
        [:IE, "D12"],
        [:IE, "D13"],
        [:IE, "D6W"],
        [:IE, "F93"],
        [:IE, "H14"],
      ].each do |country, zip|
        assert Worldwide.region(code: country).valid_zip?(zip, partial_match: true), "Partial zip #{zip} should be valid for #{country}"
      end
    end

    test "#valid_zip? with invalid partial zip" do
      [
        [:CA, "A"],
        [:CA, ""],
        [:GB, "s"],
        [:GB, ""],
        [:GB, "K1A"],
        [:IE, "D1"],
        [:IE, "s"],
        [:IE, "V95 K"],
        [:US, "123"],
        [:US, "150225"],
        [:US, "ab123"],
      ].each do |country, zip|
        refute Worldwide.region(code: country).valid_zip?(zip, partial_match: true), "Partial zip #{zip} should be invalid for #{country}"
      end
    end

    test "#valid_zip? follows a reassigned zip_regex and partial_zip_regex" do
      region = Region.new(iso_code: "ZZ", country: true)
      region.zip_regex = "^\\d{4}$"
      region.partial_zip_regex = "^\\d{2}"

      assert region.valid_zip?("1234")
      assert region.valid_zip?("12", partial_match: true)

      region.zip_regex = "^[A-Z]{4}$"
      region.partial_zip_regex = "^[A-Z]{2}"

      refute region.valid_zip?("1234")
      assert region.valid_zip?("ABCD")
      refute region.valid_zip?("12", partial_match: true)
      assert region.valid_zip?("AB", partial_match: true)

      region.zip_regex = nil
      region.partial_zip_regex = nil

      assert region.valid_zip?("anything")
      refute region.valid_zip?("AB", partial_match: true)
    end

    test "#valid_zip? works on a frozen region" do
      region = Region.new(iso_code: "ZZ", country: true)
      region.zip_regex = "^\\d{4}$"
      region.freeze

      assert region.valid_zip?("1234")
      refute region.valid_zip?("123")
    end
  end
end
