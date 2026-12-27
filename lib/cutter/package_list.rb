# frozen_string_literal: true

require_relative "mapping_rule"
require_relative "setting_rules"
require_relative "version_files_setting"
require_relative "winget_setting"

module Cutter
  class PackageList
    PACKAGE = MappingRule.new({ "prefix" => SettingRules.method(:prefix), "changelog" => SettingRules.method(:path),
                                "version-files" => VersionFilesSetting::VERSION_FILES,
                                "winget" => WinGetSetting::PACKAGE },
                              stranger: "is not a key of a package", required: %w[prefix changelog])

    def initialize(packages, path)
      @packages = packages
      @path = path
    end

    def problem = each || twice

    private

    def each = @packages.each_index.lazy.filter_map { PACKAGE.call(@packages.fetch(it), @path.index(it)) }.first

    def twice
      # JSON Schema can't say that one key of a list's items is unique, so
      # the published schema leaves this rule to Cutter's own check.
      prefixes = @packages.map { it.fetch("prefix") }
      again = prefixes.each_index.find { prefixes.index(prefixes.fetch(it)) != it }
      prefix(again).problem("gives the same tag prefix as #{prefix(prefixes.index(prefixes.fetch(again)).to_i)}") if
        again
    end

    def prefix(at) = @path.index(at).key("prefix")
  end
end
