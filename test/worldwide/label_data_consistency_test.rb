# frozen_string_literal: true

require "test_helper"

# Assertions that the label catalog in data/regions/_labels follows the expected patterns

module Worldwide
  class LabelDataConsistencyTest < ActiveSupport::TestCase
    LABELS_ROOT = File.join(Worldwide::Paths::REGIONS_ROOT, "_labels")

    setup do
      @catalog = Dir[File.join(LABELS_ROOT, "*.yml")].to_h do |file_name|
        locale = File.basename(file_name, ".yml")
        [locale, YAML.safe_load_file(file_name)]
      end
    end

    test "the catalog has a file for each locale of the default field labels" do
      default_locales = Dir[File.join(Worldwide::Paths::REGIONS_ROOT, "_default", "*.yml")].map { |file_name| File.basename(file_name, ".yml") }

      assert_equal default_locales.sort, @catalog.keys.sort
    end

    test "every file holds only worldwide._labels for its own locale" do
      @catalog.each do |locale, yml|
        assert_equal [locale], yml.keys, "#{locale}.yml"
        assert_equal ["worldwide"], yml[locale].keys, "#{locale}.yml"
        assert_equal ["_labels"], yml[locale]["worldwide"].keys, "#{locale}.yml"
      end
    end

    test "every file has the names of the English file, each with a default text" do
      english_names = labels("en").keys

      @catalog.each_key do |locale|
        assert_equal english_names.sort, labels(locale).keys.sort, "#{locale}.yml"

        labels(locale).each do |name, texts|
          assert_empty texts.keys - ["default", "optional"], "#{name} in #{locale}.yml"
          assert_predicate texts["default"], :present?, "#{name} in #{locale}.yml has no default text"
        end
      end
    end

    test "a name has an optional text in every locale or in none" do
      labels("en").each_key do |name|
        with_optional = @catalog.keys.select { |locale| labels(locale)[name].key?("optional") }

        assert_includes [[], @catalog.keys.sort], with_optional.sort, "optional texts of #{name}"
      end
    end

    test "an optional text is its default text with a note in parentheses" do
      @catalog.each_key do |locale|
        labels(locale).each do |name, texts|
          next unless texts.key?("optional")

          assert_not_equal texts["default"], texts["optional"], "#{name} in #{locale}.yml"
          assert_equal texts["default"], texts["optional"].gsub(/ ?[\(（][^\)）]*[\)）]/, ""), "#{name} in #{locale}.yml"
        end
      end
    end

    private

    def labels(locale)
      @catalog.fetch(locale).fetch(locale).fetch("worldwide").fetch("_labels")
    end
  end
end
