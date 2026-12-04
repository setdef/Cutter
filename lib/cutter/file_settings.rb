# frozen_string_literal: true

require_relative "backports"
require_relative "build_cop/file_settings"
require_relative "package_line"
require_relative "packages"
require_relative "sole_project"

module Cutter
  class FileSettings
    # A key the file leaves out takes the documented default of the input it
    # replaces, not the input's value, which Cutter can't tell from that
    # default. With no packages, the repository is one project.
    DEFAULTS = { "changelog" => "CHANGELOG.md", "record-command" => "", "title" => "", "release-without-tag" => true }
               .freeze

    # The keys of the release and version workflows' settings.
    RELEASE_KEYS = [*DEFAULTS.keys, "packages"].freeze

    def initialize(values)
      @given = values
      @values = DEFAULTS.merge(values)
    end

    def release? = @given.keys.intersect?(RELEASE_KEYS)

    def packages
      lines = pairs.map { |prefix, changelog| PackageLine.new(prefix, changelog) }
      lines.empty? ? SoleProject.new(changelog) : Packages.new(lines, changelog)
    end

    def title = @values.fetch("title")

    def record_command = @values.fetch("record-command")

    def release_without_tag? = @values.fetch("release-without-tag")

    def backports = Backports.read(@values["backports"].to_h)

    def build_cop? = @values.key?("build-cop")

    def build_cop = BuildCop::FileSettings.new(@values["build-cop"].to_h)

    def recorded = { changelog:, packages: pairs.map { it.join(" ") }.join("\n") }

    private

    def changelog = @values.fetch("changelog")

    def pairs = @values["packages"].to_a.map { [it.fetch("prefix"), it.fetch("changelog")] }
  end
end
