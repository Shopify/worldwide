# frozen_string_literal: true

require "test_helper"
require "open3"

module Worldwide
  # ActiveSupport::TestCase loads ActiveSupport's core extensions, which hides any that Worldwide
  # uses without requiring. This runs Worldwide in a fresh Ruby process, the way an app without
  # Rails would.
  class PlainRubyTest < ActiveSupport::TestCase
    test "works without Rails loading ActiveSupport's core extensions" do
      script = <<~RUBY
        require "worldwide"
        Worldwide::Config.configure_i18n
        puts Worldwide::Names.full(given: "Ana", surname: "Lima")
        puts Worldwide::Names.abbreviated(given: "Ana", surname: "Lima")
        puts Worldwide.address(country_code: "BR", street_name: "Av Paulista", street_number: "1578").concatenate_address1.delete("\\u2060")
        puts Worldwide::TimeZone.all.any?
      RUBY

      output, status = Open3.capture2e(RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), "-e", script)

      assert_predicate status, :success?, output
      assert_equal ["Ana Lima", "AL", "Av Paulista, 1578", "true"], output.lines.map(&:chomp)
    end
  end
end
