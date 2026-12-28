# frozen_string_literal: true

require_relative "declared_files"
require_relative "key_path"
require_relative "package_line"
require_relative "packages"
require_relative "project_files"
require_relative "read_once"
require_relative "sole_project"
require_relative "tag_form"
require_relative "version_entries"

module Cutter
  class ListedProjects
    def initialize(values, branches)
      @values = values
      @branches = branches
      @entries = VersionEntries.new(values)
      @reads = ReadOnce.new
    end

    def packages
      listed = @values["packages"].to_a
      return SoleProject.new(changelog, files_of(@values, KeyPath.new, @entries.sole), tag_form) if listed.empty?

      Packages.new(listed.each_with_index.map { |entry, at| line(entry, at) }, changelog)
    end

    private

    def changelog = @values.fetch("changelog")

    def line(entry, at)
      files = files_of(entry, KeyPath.new.key("packages").index(at), @entries.package(at))
      PackageLine.new(entry.fetch("prefix"), entry.fetch("changelog"), files, tag_form)
    end

    def tag_form = (@values["breaking"] == "pre-release" ? PrereleaseForm : TagForm).new(branches: @branches)

    def files_of(mapping, place, entries) = ProjectFiles.new(DeclaredFiles.of(mapping, place), entries, @reads)
  end
end
