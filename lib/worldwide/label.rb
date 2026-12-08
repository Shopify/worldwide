# frozen_string_literal: true

module Worldwide
  # A label from the label catalog in `data/regions/_labels`.
  # The catalog holds labels by name, not by country, so that address forms of
  # several countries can share one text, such as `town` or `house_number_and_addition`.
  class Label
    attr_reader :name

    def initialize(name:)
      @name = name.to_s.downcase.to_sym
    end

    def label(locale: I18n.locale)
      lookup("default", locale: locale)
    end

    def label_marked_optional(locale: I18n.locale)
      lookup("optional", locale: locale)
    end

    private

    def lookup(key_suffix, locale:)
      key = "worldwide._labels.#{@name}.#{key_suffix}"

      I18n.with_locale(locale) { I18n.t(key, default: nil) } ||
        I18n.with_locale(:en) { I18n.t(key, default: nil) }
    end
  end
end
