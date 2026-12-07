# frozen_string_literal: true

require_relative "version_kind"
require_relative "version_line"

module Cutter
  class VersionFile
    VERSION_RB = { "before" => 'VERSION = "', "after" => '"' }.freeze
    QUOTED = { "before" => '"version": "', "after" => '"' }.freeze
    TOML = { "before" => 'version = "', "after" => '"' }.freeze
    # A locked package's line, below the line that names it.
    LOCKED = TOML.merge("below" => %(name = "#{VersionKind::NAME}")).freeze

    # The kinds Cutter ships, each in the form a project declares a file:
    # the lines as the common tool for the kind writes them.
    KINDS = { "version.rb" => VersionKind.new(VERSION_RB),
              "gemspec" => VersionKind.new({ "before" => ".version = '", "after" => "'" }),
              "package.json" => VersionKind.new(QUOTED),
              "Cargo.toml" => VersionKind.new(TOML.merge("below" => "[package]")),
              "pyproject.toml" => VersionKind.new(TOML.merge("below" => "[project]")),
              # The gem's line under PATH, and under CHECKSUMS.
              "Gemfile.lock" => NamedKind.new(NamedKind::AS_GIVEN,
                                              { "before" => "    #{VersionKind::NAME} (", "after" => ")" },
                                              { "below" => "CHECKSUMS", "before" => "  #{VersionKind::NAME} (",
                                                "after" => ")" }),
              "Cargo.lock" => NamedKind.new(NamedKind::AS_GIVEN, LOCKED),
              "uv.lock" => NamedKind.new(NamedKind::NORMALIZED, LOCKED),
              # The package's own version, which npm writes first, and its
              # entry in packages.
              "package-lock.json" => VersionKind.new(QUOTED, QUOTED.merge("below" => '"": {')) }.freeze

    def self.list(declarations) = declarations.to_a.flat_map { declared(it) }

    def self.declared(declaration)
      kind = declaration["kind"]
      lines = kind ? KINDS.fetch(kind).lines(declaration["name"]) : [VersionLine.declared(declaration)]
      lines.map { new(declaration.fetch("path"), it) }
    end

    def initialize(path, line)
      @path = path
      @line = line
    end

    # @dynamic path
    attr_reader :path

    def stated(text) = @line.stated(text)

    def written(text, version) = @line.written(text, version)

    def key = [@path, *@line.key]
  end
end
