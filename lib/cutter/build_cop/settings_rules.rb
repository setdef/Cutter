# frozen_string_literal: true

require_relative "../list_rule"
require_relative "../mapping_rule"
require_relative "../setting_rules"
require_relative "days"

module Cutter
  module BuildCop
    module SettingsRules
      # The characters the `branches` input splits its patterns at.
      SPACE = /[ \t\n\v\f\r]/

      def self.pattern(value, path)
        SettingRules.string(value, path) ||
          (path.problem("is not a branch name or pattern with no space") if value.empty? || SPACE.match?(value))
      end

      def self.days(value, path)
        return if value.is_a?(Numeric) && Days.usable?(value)

        path.problem("is not a number above 0 and at most #{Days::MOST}")
      end

      BUILD_COP = MappingRule.new({ "branches" => ListRule.new(method(:pattern)),
                                    "per-push-workflow" => SettingRules.method(:string),
                                    "days" => method(:days) },
                                  stranger: "is not a setting of the build cop's")
    end
  end
end
