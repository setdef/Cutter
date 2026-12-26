# frozen_string_literal: true

require_relative "locked_line"
require_relative "optional_section_line"
require_relative "version_line"

module Cutter
  class VersionKind
    # The text that stands for the package's name in a kind's lines.
    NAME = "{name}"

    def initialize(*lines, spelling: VersionSpelling::SEMVER)
      @lines = lines
      @spelling = spelling
    end

    def named? = false

    def lines(_name = nil) = lines_of("")

    private

    def lines_of(name)
      @lines.map { |line| line_of(line.transform_values { it.gsub(NAME, name) }) }
    end

    def line_of(texts)
      return LockedLine.of(texts, @spelling) if texts.key?("pin")

      form = texts.key?("optional") ? OptionalSectionLine : VersionLine
      form.declared(texts, @spelling)
    end
  end

  class NamedKind < VersionKind
    # A name as the lockfile writes it.
    AS_GIVEN = ->(name) { name }
    # uv writes a project's name as PEP 503 normalizes it: lowercase, with
    # each run of `-`, `_`, and `.` as one `-` (checked with uv 0.13.8).
    NORMALIZED = ->(name) { name.gsub(/[-_.]+/, "-").downcase }

    def initialize(form, *lines, spelling: VersionSpelling::SEMVER)
      super(*lines, spelling:)
      @form = form
    end

    def named? = true

    def lines(name = nil) = lines_of(@form.call(name.to_s))
  end
end
