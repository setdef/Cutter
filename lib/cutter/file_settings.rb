# frozen_string_literal: true

require_relative "build_cop/file_settings"
require_relative "file_only_settings"
require_relative "only_in_file"
require_relative "package_line"
require_relative "packages"

module Cutter
  class FileSettings
    include OnlyInFile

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
      @file_only = FileOnlySettings.new(values)
    end

    # @dynamic file_only
    attr_reader :file_only

    def inputs_given? = false

    def named(branches) = FileSettings.new(@given.merge(branches.to_h))

    def beyond(keys) = @given.except(*keys)

    def release? = @given.keys.intersect?(RELEASE_KEYS)

    def packages
      lines = entries.each_with_index.map do |entry, at|
        PackageLine.entry(entry, @file_only.package_files(entry, at), @file_only.tag_form)
      end
      lines.empty? ? @file_only.sole(changelog) : Packages.new(lines, changelog)
    end

    def title = @values.fetch("title")

    def record_command = @values.fetch("record-command")

    def release_without_tag? = @values.fetch("release-without-tag")

    def build_cop = (BuildCop::FileSettings.new(@values["build-cop"].to_h, branches) if @values.key?("build-cop"))

    def recorded = { changelog:, packages: pairs.map { it.join(" ") }.join("\n") }

    private

    def changelog = @values.fetch("changelog")

    def entries = @values["packages"].to_a

    def pairs = entries.map { [it.fetch("prefix"), it.fetch("changelog")] }
  end
end
