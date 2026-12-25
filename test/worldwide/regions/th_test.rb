# frozen_string_literal: true

require "test_helper"

module Worldwide
  class ThTest < ActiveSupport::TestCase
    # Each postal code belongs to the first province, and Thailand Post also assigns it to subdistricts of the second.
    # Source: https://file.thailandpost.com/upload/content/_5e856abf6c77a.pdf (May 2018)
    CROSSING_POSTAL_CODES = {
      "13180" => ["TH-14", "TH-13"],
      "13240" => ["TH-14", "TH-16"],
      "18220" => ["TH-19", "TH-16"],
      "18250" => ["TH-19", "TH-14"],
      "18270" => ["TH-19", "TH-14"],
      "20150" => ["TH-S", "TH-20"],
      "22160" => ["TH-22", "TH-21"],
      "30130" => ["TH-30", "TH-19"],
      "36220" => ["TH-36", "TH-30"],
      "58130" => ["TH-58", "TH-50"],
      "70190" => ["TH-70", "TH-71"],
      "70210" => ["TH-70", "TH-74"],
      "71170" => ["TH-71", "TH-72"],
      "80240" => ["TH-80", "TH-81"],
      "83000" => ["TH-83", "TH-82"],
    }.freeze

    test "a postal code that crosses a province boundary is valid for only the provinces that it serves" do
      thailand = Worldwide.region(code: "TH")

      CROSSING_POSTAL_CODES.each do |zip, province_codes|
        accepting = thailand.zones.select { |zone| zone.valid_zip?(zip) }.map(&:legacy_code)

        assert_equal province_codes.sort, accepting.sort, "Unexpected provinces accept #{zip}"
      end
    end

    test "a postal code that crosses a province boundary infers its main province" do
      CROSSING_POSTAL_CODES.each do |zip, (main_province, _)|
        assert_equal main_province, Worldwide.region(code: "TH").zone(zip: zip).legacy_code, "Unexpected province for #{zip}"
      end
    end

    test "a neighbouring postal code that does not cross the boundary is still invalid for the other province" do
      refute Worldwide.region(code: "TH").zone(code: "TH-19").valid_zip?("30140")
      refute Worldwide.region(code: "TH").zone(code: "TH-30").valid_zip?("18180")
    end

    test "a Saraburi address with postal code 30130 has no errors, but a Khon Kaen address does" do
      fields = { address1: "1 Moo 1, Lam Phaya Klang", city: "Muak Lek", zip: "30130", country_code: "TH" }

      assert_empty Worldwide.address(**fields, province_code: "TH-19").errors
      assert_includes(
        Worldwide.address(**fields, province_code: "TH-40").errors,
        [:zip, :invalid_for_country_and_province],
      )
    end

    test "every province resolves by its Thai name, with and without จังหวัด, in English and in Thai" do
      thailand = Worldwide.region(code: "TH")
      locales = [:en, :th]

      thailand.zones.each do |zone|
        full_name = zone.full_name(locale: :th)

        [full_name, full_name.delete_prefix("จังหวัด")].each do |name|
          locales.each do |locale|
            I18n.with_locale(locale) do
              assert_equal zone.legacy_code, thailand.zone(name: name).legacy_code, "Unexpected province for #{name} in #{locale}"
            end
          end
        end
      end
    end

    test "no province name or alternate matches another province" do
      names = Worldwide.region(code: "TH").zones.flat_map do |zone|
        [zone.legacy_name, *zone.name_alternates].map(&:upcase).uniq
      end

      assert_equal names.uniq, names
    end

    test "Google's Latin spellings that differ from ours resolve" do
      {
        "Chumpon" => "TH-86",
        "Phang Nga" => "TH-82",
        "Phattalung" => "TH-93",
        "Suphanburi" => "TH-72",
      }.each do |name, code|
        assert_equal code, Worldwide.region(code: "TH").zone(name: name).legacy_code
      end
    end
  end
end
