# frozen_string_literal: true

require_relative "version_line"

module Cutter
  class VersionFile
    # The kinds Cutter ships, each in the form a project declares a file:
    # the line as the common tool for the kind writes it.
    KINDS = { "version.rb" => { "before" => 'VERSION = "', "after" => '"' },
              "gemspec" => { "before" => ".version = '", "after" => "'" },
              "package.json" => { "before" => '"version": "', "after" => '"' },
              "Cargo.toml" => { "below" => "[package]", "before" => 'version = "', "after" => '"' },
              "pyproject.toml" => { "below" => "[project]", "before" => 'version = "', "after" => '"' } }.freeze

    def self.list(declarations) = declarations.to_a.map { declared(it) }

    def self.declared(declaration)
      kind = declaration["kind"]
      line = kind ? KINDS.fetch(kind) : declaration
      new(declaration.fetch("path"),
          VersionLine.new(before: line.fetch("before"), after: line.fetch("after"), below: line["below"]))
    end

    def initialize(path, line)
      @path = path
      @line = line
    end

    # @dynamic path
    attr_reader :path

    def stated(text) = @line.stated(text)

    def written(text, version) = @line.written(text, version)
  end
end
