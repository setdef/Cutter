# frozen_string_literal: true

require_relative "backports_setting"
require_relative "build_cop/settings_rules"
require_relative "key_path"
require_relative "mapping_rule"
require_relative "packages_rule"
require_relative "setting_rules"
require_relative "version_files_setting"

module Cutter
  module SettingsCheck
    # Each setting, with the rule its value follows: the rule of the input
    # it replaces.
    SETTINGS = MappingRule.new({ "changelog" => SettingRules.method(:path), "packages" => PackagesRule,
                                 "record-command" => SettingRules.method(:string),
                                 "title" => SettingRules.method(:string),
                                 "release-without-tag" => SettingRules.method(:boolean),
                                 "tags-without-v" => SettingRules.method(:boolean),
                                 "build-cop" => BuildCop::SettingsRules::BUILD_COP,
                                 "backports" => BackportsSetting::BACKPORTS,
                                 "version-files" => VersionFilesSetting::VERSION_FILES,
                                 "version-from" => VersionFilesSetting.method(:declaration) },
                               stranger: "is not a setting of Cutter's")

    # A declared line gives one project's version, which no package shares,
    # and Cutter reads it and writes no version file.
    VERSION_FROM_BESIDE = {
      "packages" => "declares the version of a repository of one project, beside packages: leave it out, and let " \
                    "each package's changelog call for its versions",
      "version-files" => "is beside a version-files list that isn't empty: Cutter reads the version from the " \
                         "declared line, and writes no version file, so leave version-files out or empty"
    }.freeze

    def self.problem(document)
      SETTINGS.call(document, KeyPath.new) || beside_packages(document) || version_from(document)
    end

    def self.version_from(document)
      return unless document.is_a?(Hash) && document.key?("version-from")

      beside = VERSION_FROM_BESIDE.keys.find { !document[it].to_a.empty? }
      KeyPath.new.key("version-from").problem(VERSION_FROM_BESIDE.fetch(beside)) if beside
    end

    def self.beside_packages(document)
      # A repository of several packages declares each package's files in
      # its entry, so the files of one project can't be told whose they are.
      return unless document.is_a?(Hash) && document.key?("version-files") && !document["packages"].to_a.empty?

      KeyPath.new.key("version-files").problem("gives the version files of a repository of one project, beside " \
                                               "packages: give each package's version-files in its entry of " \
                                               "packages")
    end
  end
end
