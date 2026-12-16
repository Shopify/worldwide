# frozen_string_literal: true

require "test_helper"

module Worldwide
  class AeTest < ActiveSupport::TestCase
    setup do
      @region = Worldwide.region(code: "AE")
    end

    test "Abu Dhabi is found by its Arabic name written with or without a space" do
      ["أبوظبي", "أبو ظبي", "Abu Dhabi"].each do |name|
        assert_equal "AE-AZ", @region.zone(name: name).iso_code, "Expected #{name.inspect} to find Abu Dhabi"
      end
    end
  end
end
