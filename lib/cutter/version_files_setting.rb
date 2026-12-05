# frozen_string_literal: true

require_relative "list_rule"
require_relative "mapping_rule"
require_relative "series"
require_relative "setting_rules"
require_relative "version_file"

module Cutter
  module VersionFilesSetting
    # A declaration's own line, in place of a kind's.
    OWN = %w[before after below].freeze

    def self.kind(value, path)
      kinds = VersionFile::KINDS.keys
      SettingRules.string(value, path) ||
        (path.problem("is not a kind Cutter knows: #{Series.new(kinds, 'or')}") unless kinds.include?(value))
    end

    def self.text(value, path)
      # A line pattern describes one line, and no line holds a line break.
      SettingRules.string(value, path) || (path.problem("holds a line break") if value.match?(/[\r\n]/))
    end

    def self.below(value, path) = text(value, path) || (path.problem("is empty") if value.empty?)

    DECLARATION = MappingRule.new({ "path" => SettingRules.method(:path), "kind" => method(:kind),
                                    "before" => method(:text), "after" => method(:text), "below" => method(:below) },
                                  stranger: "is not a key of a version file", required: %w[path])

    def self.declaration(value, path) = DECLARATION.call(value, path) || shape(value, path)

    def self.shape(declaration, path) = mixed(declaration, path) || lacking(declaration, path)

    def self.mixed(declaration, path)
      own = OWN.select { declaration.key?(it) }
      path.problem("has a kind and its own #{Series.new(own)}: give one or the other") if
        declaration.key?("kind") && !own.empty?
    end

    def self.lacking(declaration, path)
      missing = OWN.take(2).reject { declaration.key?(it) }
      path.problem("has no kind, and no #{Series.new(missing)}") unless declaration.key?("kind") || missing.empty?
    end

    VERSION_FILES = ListRule.new(method(:declaration))
  end
end
