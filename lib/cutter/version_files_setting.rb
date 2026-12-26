# frozen_string_literal: true

require_relative "declaration_shape"
require_relative "list_rule"
require_relative "mapping_rule"
require_relative "place_shape"
require_relative "series"
require_relative "setting_rules"
require_relative "version_file"

module Cutter
  module VersionFilesSetting
    def self.kind(value, path)
      kinds = VersionFile::KINDS.keys
      SettingRules.string(value, path) ||
        (path.problem("is not a kind Cutter knows: #{Series.new(kinds, 'or')}") unless kinds.include?(value))
    end

    def self.text(value, path)
      # A line pattern describes one line, and no line holds a line break.
      SettingRules.string(value, path) || (path.problem("holds a line break") if value.match?(/[\r\n]/))
    end

    def self.filled(value, path) = text(value, path) || (path.problem("is empty") if value.empty?)

    DECLARATION = MappingRule.new({ "path" => SettingRules.method(:path), "paths" => SettingRules.method(:path),
                                    "kind" => method(:kind),
                                    "name" => method(:filled), "before" => method(:text), "after" => method(:text),
                                    "below" => method(:filled) },
                                  stranger: "is not a key of a version file")

    def self.declaration(value, path)
      DECLARATION.call(value, path) || PlaceShape.new(value, path).problem || DeclarationShape.new(value, path).problem
    end

    VERSION_FILES = ListRule.new(method(:declaration))
  end
end
