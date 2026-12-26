# frozen_string_literal: true

require_relative "branch_name"
require_relative "file_path"
require_relative "tag_prefix"

module Cutter
  module SettingRules
    def self.string(value, path) = (path.problem("is not a string") unless value.is_a?(String))

    def self.boolean(value, path) = (path.problem("is not true or false") unless [true, false].include?(value))

    def self.path(value, path)
      return string(value, path) unless value.is_a?(String)

      # FilePath takes an empty path for one with no parts, which the
      # contents API reads as the repository's root, a folder.
      path.problem("is not a path from the repository's root with no empty part, and no part . or ..") if
        value.empty? || !FilePath.file?(value)
    end

    def self.branch(value, path) = named(BranchName, value, path)

    def self.prefix(value, path) = named(TagPrefix, value, path)

    def self.named(kind, value, path) = string(value, path) || kind.new(value).problem&.then { path.problem(it) }

    # What a breaking entry does from 1.0.0 on.
    BREAKING = %w[auto-release pre-release].freeze

    def self.breaking(value, path)
      (path.problem("is not auto-release or pre-release") unless BREAKING.include?(value))
    end
  end
end
