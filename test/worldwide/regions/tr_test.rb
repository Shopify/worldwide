# frozen_string_literal: true

require "test_helper"

module Worldwide
  class TrTest < ActiveSupport::TestCase
    # People write each il (province) of Türkiye with Turkish letters, such as "Çanakkale", and also
    # with ASCII letters, such as "Canakkale".
    TURKISH_TO_ASCII = {
      "â" => "a",
      "Â" => "A",
      "ç" => "c",
      "Ç" => "C",
      "ğ" => "g",
      "Ğ" => "G",
      "ı" => "i",
      "İ" => "I",
      "ö" => "o",
      "Ö" => "O",
      "ş" => "s",
      "Ş" => "S",
      "ü" => "u",
      "Ü" => "U",
    }.freeze
    TURKISH_LETTERS = Regexp.union(TURKISH_TO_ASCII.keys)
    LOCALES = [:en, :tr].freeze

    setup do
      @region = Worldwide.region(code: "TR")
    end

    test "Türkiye has 81 zones" do
      assert_equal 81, @region.zones.size
    end

    test "each zone has the ASCII spelling of each of its names as a name or an alternate" do
      @region.zones.each do |zone|
        names = [zone.legacy_name, *zone.name_alternates]
        upcased_names = names.map(&:upcase)

        names.each do |name|
          ascii = ascii_spelling(name)

          assert_includes upcased_names, ascii.upcase, "Expected #{zone.iso_code} to have #{ascii.inspect} as a name or an alternate"
        end
      end
    end

    test "each zone resolves by the Turkish capital letters of its Turkish spelling, in English and in Turkish" do
      @region.zones.each do |zone|
        turkish_spellings(zone).each do |name|
          capitals = name.upcase(:turkic)

          LOCALES.each do |locale|
            resolved = I18n.with_locale(locale) { @region.zone(name: capitals) }

            assert_equal zone.iso_code, resolved.iso_code, "Expected #{capitals.inspect} to resolve to #{zone.iso_code} in #{locale}"
          end
        end
      end
    end

    test "each zone resolves by its name and by each alternate, in English and in Turkish" do
      @region.zones.each do |zone|
        [zone.legacy_name, *zone.name_alternates].each do |name|
          LOCALES.each do |locale|
            resolved = I18n.with_locale(locale) { @region.zone(name: name) }

            assert_equal zone.iso_code, resolved.iso_code, "Expected #{name.inspect} to resolve to #{zone.iso_code} in #{locale}"
          end

          assert zone.has_name?(name), "Expected #{zone.iso_code} to have the name #{name.inspect}"
        end
      end
    end

    test "Istanbul, Izmir and Diyarbakir resolve with and without the dotted capital I" do
      {
        "TR-34" => ["Istanbul", "İstanbul", "ISTANBUL", "İSTANBUL", "istanbul"],
        "TR-35" => ["Izmir", "İzmir", "IZMIR", "İZMİR", "izmir"],
        "TR-21" => ["Diyarbakır", "Diyarbakir", "DIYARBAKIR", "DİYARBAKIR"],
      }.each do |code, names|
        names.each do |name|
          LOCALES.each do |locale|
            resolved = I18n.with_locale(locale) { @region.zone(name: name) }

            assert_equal code, resolved.iso_code, "Expected #{name.inspect} to resolve to #{code} in #{locale}"
          end
        end
      end
    end

    test "a zone resolves by its Turkish spelling and by its ASCII spelling" do
      {
        "TR-17" => ["Çanakkale", "Canakkale"],
        "TR-30" => ["Hakkâri", "Hakkari"],
        "TR-63" => ["Şanlıurfa", "Sanliurfa"],
        "TR-76" => ["Iğdır", "Igdir"],
      }.each do |code, names|
        names.each do |name|
          assert_equal code, @region.zone(name: name).iso_code, "Expected #{name.inspect} to resolve to #{code}"
        end
      end
    end

    private

    def ascii_spelling(name)
      name.gsub(TURKISH_LETTERS, TURKISH_TO_ASCII)
    end

    # The names of a zone without its ASCII alternates and its alternates in capital letters.
    def turkish_spellings(zone)
      names = [zone.legacy_name, *zone.name_alternates]
      ascii_alternates = names.select { |name| names.any? { |other| other != name && ascii_spelling(other) == name } }

      (names - ascii_alternates).reject { |name| name == name.upcase(:turkic) }
    end
  end
end
