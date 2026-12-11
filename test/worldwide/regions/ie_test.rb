# frozen_string_literal: true

require "test_helper"

module Worldwide
  class IeTest < ActiveSupport::TestCase
    # Eircode routing key K67 (Swords and Dublin Airport) is a Dublin routing key, but it also serves
    # addresses in parts of County Meath on the Fingal border, around Ashbourne. "K67 X2Y3" is a
    # made-up Eircode.
    K67_EIRCODE = "K67 X2Y3"

    setup do
      @region = Worldwide.region(code: "IE")
    end

    test "a K67 Eircode is valid for Dublin and for Meath" do
      ["D", "MH"].each do |zone_code|
        zone = @region.zone(code: zone_code)

        assert zone.valid_zip?(K67_EIRCODE), "Expected #{K67_EIRCODE} to be valid for IE-#{zone_code}"
        assert zone.valid_zone_zip?(K67_EIRCODE), "Expected #{K67_EIRCODE} to be a valid zone zip for IE-#{zone_code}"
        assert zone.valid_zip?("K67", partial_match: true), "Expected K67 to be a valid partial zip for IE-#{zone_code}"
      end
    end

    test "a K67 Eircode is invalid for a county that K67 does not serve" do
      ["CO", "KE"].each do |zone_code|
        zone = @region.zone(code: zone_code)

        refute zone.valid_zip?(K67_EIRCODE), "Expected #{K67_EIRCODE} to be invalid for IE-#{zone_code}"
        refute zone.valid_zone_zip?(K67_EIRCODE), "Expected #{K67_EIRCODE} to be an invalid zone zip for IE-#{zone_code}"
      end
    end

    test "a K67 Eircode infers Dublin" do
      [K67_EIRCODE, "K67X2Y3", "k67 x2y3"].each do |zip|
        assert_equal "D", @region.zone(zip: zip).legacy_code, "Expected #{zip.inspect} to infer IE-D"
      end
    end

    test "a K67 Eircode normalizes with or without the space" do
      ["K67 X2Y3", "K67X2Y3", "k67x2y3", " k67 x2y3 "].each do |zip|
        assert_equal K67_EIRCODE, Zip.normalize(country_code: "IE", zip: zip), "Expected #{zip.inspect} to normalize"
      end
    end

    test "an address with a K67 Eircode has no postal code error in Dublin or Meath, but has one in Cork" do
      ["D", "MH"].each do |province_code|
        address = Worldwide.address(
          address1: "1 Main Street",
          city: "Example",
          country_code: "IE",
          province_code: province_code,
          zip: "k67x2y3",
        )

        assert_empty address.errors.select { |field, _| field == :zip }, "Expected no zip error for IE-#{province_code}"
      end

      address = Worldwide.address(
        address1: "1 Main Street",
        city: "Example",
        country_code: "IE",
        province_code: "CO",
        zip: K67_EIRCODE,
      )

      assert_includes address.errors, [:zip, :invalid_for_country_and_province]
    end
  end
end
