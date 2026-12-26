# frozen_string_literal: true

require_relative "covered_lines"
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
    # the lines as the common tool for the kind writes them, with a
    # pre-release's version spelled as that tool spells it. The lockfiles
    # here keep a line for the project's own version, and refuse a locked
    # install once only the manifest's version has moved: Bundler 4.0.20 with
    # BUNDLE_FROZEN=true, Cargo 1.100.1 with --locked, and uv 0.13.8 with
    # --locked failed. npm 11.20.0's npm ci passed, though it keeps two lines.
    KINDS = { "version.rb" => VersionKind.new(VERSION_RB, spelling: VersionSpelling::RUBYGEMS),
              "gemspec" => VersionKind.new({ "before" => ".version = '", "after" => "'" }, spelling: VersionSpelling::RUBYGEMS),
              "package.json" => VersionKind.new(QUOTED),
              "Cargo.toml" => VersionKind.new(TOML.merge("below" => "[package]")),
              "pyproject.toml" => VersionKind.new(TOML.merge("below" => "[project]"), spelling: VersionSpelling::PEP440),
              # The gem's line under PATH, and under CHECKSUMS. An older
              # Bundler writes no CHECKSUMS section, and the second line's
              # text is then found in the gem's line under PATH, which holds
              # it, so both lines read and write that one. A gem that requires
              # another at one version has a line `invoice (= 0.4.0)` under its
              # own, two spaces deeper.
              "Gemfile.lock" => NamedKind.new(NamedKind::AS_GIVEN,
                                              { "before" => "    #{VersionKind::NAME} (", "after" => ")",
                                                "pin" => "      #{VersionKind::NAME} (= " },
                                              { "below" => "CHECKSUMS", "optional" => "yes",
                                                "before" => "  #{VersionKind::NAME} (", "after" => ")" },
                                              spelling: VersionSpelling::RUBYGEMS),
              "Cargo.lock" => NamedKind.new(NamedKind::AS_GIVEN, LOCKED),
              "uv.lock" => NamedKind.new(NamedKind::NORMALIZED, LOCKED, spelling: VersionSpelling::PEP440),
              # The package's own version, which npm writes first, and its
              # entry in packages. npm indents the lockfile as package.json is
              # indented, with spaces or tabs, so the indentation is not fixed.
              "package-lock.json" => VersionKind.new(QUOTED, QUOTED.merge("below" => '"": {')) }.freeze

    def self.list(declarations) = declarations.to_a.flat_map { declared(it) }

    def self.declared(declaration, place = nil)
      kind = declaration["kind"]
      lines = kind ? KINDS.fetch(kind).lines(declaration["name"]) : [VersionLine.declared(declaration)]
      lines.map { new(declaration.fetch("path"), it, place) }
    end

    def initialize(path, line, place = nil)
      @path = path
      @line = line
      @place = place
    end

    # @dynamic path
    attr_reader :path

    def stated(text) = @line.stated(text)

    def reading(text) = @line.reading(text)

    def states?(text, version) = @line.states?(text, version)

    def written(text, version) = @line.written(text, version)

    def places(text) = @line.places(text)

    def readings(text) = @line.unlimited.places(text).map { read(it) }

    def read(place) = @line.read(place)

    def where(text) = @line.where(text)

    def steps = @place&.steps

    def sought = @line.sought

    def pins(kept, claimed)
      @line.pins.map { VersionFile.new(@path, CoveredLines.new(it, kept, claimed)) }
    end

    def key = [@path, *@line.key]
  end
end
