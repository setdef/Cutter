# frozen_string_literal: true

require_relative "backports_setting"
require_relative "build_cop/settings_rules"
require_relative "key_path"
require_relative "mapping_rule"
require_relative "packages_rule"
require_relative "setting_rules"

module Cutter
  module SettingsCheck
    # Each setting, with the rule its value follows: the rule of the input
    # it replaces.
    SETTINGS = MappingRule.new({ "changelog" => SettingRules.method(:path), "packages" => PackagesRule,
                                 "record-command" => SettingRules.method(:string),
                                 "title" => SettingRules.method(:string),
                                 "release-without-tag" => SettingRules.method(:boolean),
                                 "build-cop" => BuildCop::SettingsRules::BUILD_COP,
                                 "backports" => BackportsSetting::BACKPORTS },
                               stranger: "is not a setting of Cutter's")

    def self.problem(document) = SETTINGS.call(document, KeyPath.new)
  end
end
