# frozen_string_literal: true

require_relative "backport_rule_check"
require_relative "end_of_life_check"
require_relative "list_rule"
require_relative "mapping_rule"
require_relative "setting_rules"

module Cutter
  module BackportsSetting
    RULES = ListRule.new(BackportRuleCheck)

    BACKPORTS = MappingRule.new({ "fixed" => RULES, "security" => RULES, "end-of-life" => EndOfLifeCheck,
                                  "before-1.0" => SettingRules.method(:boolean) },
                                stranger: "is not a setting of the backport policy's")
  end
end
