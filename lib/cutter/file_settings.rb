# frozen_string_literal: true

require_relative "backports"
require_relative "branch_names"
require_relative "declared_files"
require_relative "key_path"
require_relative "package_line"
require_relative "packages"
require_relative "project_files"
require_relative "read_once"
require_relative "sole_project"
require_relative "tag_form"
require_relative "version_entries"
require_relative "winget/enrollment"

module Cutter
  class FileSettings
    # What a key that the file leaves out stands for. With no packages, the
    # repository is one project.
    DEFAULTS = { "changelog" => "CHANGELOG.md", "record-command" => "", "per-push-workflow" => "" }.freeze

    def initialize(values)
      @given = values
      @values = DEFAULTS.merge(values)
      @entries = VersionEntries.new(values)
      @reads = ReadOnce.new
    end

    def named(branches) = FileSettings.new(@given.merge(branches.to_h))

    def packages
      return SoleProject.new(changelog, files_of(@values, KeyPath.new, @entries.sole), tag_form) if listed.empty?

      Packages.new(listed.each_with_index.map { |entry, at| line(entry, at) }, changelog)
    end

    def record_command = @values.fetch("record-command")

    def per_push_workflow = @values.fetch("per-push-workflow")

    def branches = BranchNames.read(@values)

    def backports = Backports.read(@values["backports"].to_h)

    def winget = WinGet::Enrollment.read(@values)

    private

    def changelog = @values.fetch("changelog")

    def listed = @values["packages"].to_a

    def line(entry, at)
      files = files_of(entry, KeyPath.new.key("packages").index(at), @entries.package(at))
      PackageLine.new(entry.fetch("prefix"), entry.fetch("changelog"), files, tag_form)
    end

    def tag_form = (@values["breaking"] == "pre-release" ? PrereleaseForm : TagForm).new(branches:)

    def files_of(mapping, place, entries) = ProjectFiles.new(DeclaredFiles.of(mapping, place), entries, @reads)
  end
end
