# frozen_string_literal: true

require "test_helper"

module Worldwide
  class LabelTest < ActiveSupport::TestCase
    test "label returns the Dutch and Turkish texts" do
      [
        [:nl, :house_number_and_addition, "Huisnummer & toevoeging"],
        [:nl, :town, "Woonplaats"],
        [:nl, :other_address_details, "Overige adresgegevens"],
        [:tr, :neighborhood, "Mahalle"],
        [:tr, :district, "İlçe"],
      ].each do |locale, name, expected|
        assert_equal expected, Worldwide.label(name: name).label(locale: locale), "#{name} in #{locale}"
      end
    end

    test "label returns the English texts" do
      [
        [:house_number_and_addition, "House number & addition"],
        [:town, "Town"],
        [:other_address_details, "Other address details"],
        [:neighborhood, "Neighborhood"],
        [:district, "District"],
      ].each do |name, expected|
        assert_equal expected, Worldwide.label(name: name).label(locale: :en), name
      end
    end

    test "label_marked_optional returns the optional texts" do
      [
        [:nl, :house_number_and_addition, "Huisnummer & toevoeging (optioneel)"],
        [:nl, :other_address_details, "Overige adresgegevens (optioneel)"],
        [:tr, :neighborhood, "Mahalle (isteğe bağlı)"],
        [:tr, :district, "İlçe (İsteğe bağlı)"],
        [:en, :house_number_and_addition, "House number & addition (optional)"],
        [:en, :other_address_details, "Other address details (optional)"],
        [:en, :neighborhood, "Neighborhood (optional)"],
        [:en, :district, "District (optional)"],
      ].each do |locale, name, expected|
        assert_equal expected, Worldwide.label(name: name).label_marked_optional(locale: locale), "#{name} in #{locale}"
      end
    end

    test "town has no optional text" do
      [:nl, :tr, :en].each do |locale|
        assert_nil Worldwide.label(name: :town).label_marked_optional(locale: locale), "town in #{locale}"
      end
    end

    test "label and label_marked_optional use I18n.locale by default" do
      label = Worldwide.label(name: :house_number_and_addition)

      I18n.with_locale(:nl) do
        assert_equal "Huisnummer & toevoeging", label.label
        assert_equal "Huisnummer & toevoeging (optioneel)", label.label_marked_optional
      end
    end

    test "label falls back to English when the locale has no text" do
      label = Worldwide.label(name: :town)

      assert_equal "Town", label.label(locale: :sw)
      assert_equal "District (optional)", Worldwide.label(name: :district).label_marked_optional(locale: :sw)
    end

    test "an unknown name has no label" do
      label = Worldwide.label(name: :not_a_label)

      [:nl, :tr, :en].each do |locale|
        assert_nil label.label(locale: locale), "label in #{locale}"
        assert_nil label.label_marked_optional(locale: locale), "label_marked_optional in #{locale}"
      end
    end

    test "name accepts a string or a symbol in any case" do
      assert_equal :town, Worldwide.label(name: "Town").name
      assert_equal "Woonplaats", Worldwide.label(name: "TOWN").label(locale: :nl)
      assert_equal "Woonplaats", Worldwide::Label.new(name: :town).label(locale: :nl)
    end
  end
end
