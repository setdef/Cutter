# frozen_string_literal: true

require_relative "backports_setting"
require_relative "branch_names_rule"
require_relative "build_cop/settings_rules"
require_relative "key_path"
require_relative "mapping_rule"
require_relative "package_name"
require_relative "packages_rule"
require_relative "setting_rules"
require_relative "version_files_setting"
require_relative "winget_rule"
require_relative "winget_setting"

module Cutter
  module SettingsCheck
    # Each setting, with the rule its value follows: the rule of the input
    # it replaces.
    SETTINGS = MappingRule.new({ "changelog" => SettingRules.method(:path), "packages" => PackagesRule,
                                 "record-command" => SettingRules.method(:string),
                                 "title" => SettingRules.method(:string),
                                 "release-without-tag" => SettingRules.method(:boolean),
                                 "tags-without-v" => SettingRules.method(:boolean),
                                 "tag-tested-commits-only" => SettingRules.method(:boolean),
                                 "breaking" => SettingRules.method(:breaking),
                                 "trunk" => SettingRules.method(:branch),
                                 "stable" => SettingRules.method(:branch),
                                 "build-cop" => BuildCop::SettingsRules::BUILD_COP,
                                 "backports" => BackportsSetting::BACKPORTS,
                                 "version-files" => VersionFilesSetting::VERSION_FILES,
                                 "winget" => WinGetSetting::PROJECT },
                               stranger: "is not a setting of Cutter's")

    # What is wrong with an entry beside packages that names none.
    NAMELESS = "is beside packages, and has no #{PackageName::TEXT} in its path, paths, before, after, or below: " \
               "without it, two packages would write one place, so give it, or put the entry in one package's " \
               "version-files".freeze

    def self.problem(document)
      SETTINGS.call(document, KeyPath.new) || beside_packages(document) || BranchNamesRule.new(document).problem ||
        WinGetRule.new(document).problem
    end

    def self.beside_packages(document)
      # An entry there is each package's, so without the package's name in it,
      # two packages would write their versions in one place.
      return if !document.is_a?(Hash) || document["packages"].to_a.empty?

      entries = document["version-files"].to_a
      entries.index { !PackageName.shared?(it) }&.then { KeyPath.new.key("version-files").index(it).problem(NAMELESS) }
    end
  end
end
