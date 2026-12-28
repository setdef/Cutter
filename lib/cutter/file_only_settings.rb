# frozen_string_literal: true

require_relative "backports"
require_relative "branch_names"
require_relative "build_cop/file_settings"
require_relative "declared_files"
require_relative "key_path"
require_relative "project_files"
require_relative "read_once"
require_relative "sole_project"
require_relative "tag_form"
require_relative "version_entries"
require_relative "winget/enrollment"

module Cutter
  class FileOnlySettings
    def initialize(values = {})
      @values = values
      @entries = VersionEntries.new(values)
      @reads = ReadOnce.new
    end

    def backports = Backports.read(@values["backports"].to_h)

    def per_push_workflow = BuildCop::FileSettings.new(@values["build-cop"].to_h, branches).per_push_workflow

    def version_files = files_of(@values, KeyPath.new, @entries.sole)

    def package_files(entry, at) = files_of(entry, KeyPath.new.key("packages").index(at), @entries.package(at))

    def branches = BranchNames.read(@values)

    def for_lines
      # What the default branch forbids, a line from before that forbids too.
      # What it allows is for the files of its own commits.
      { **branches.to_h, **@values.slice("tag-tested-commits-only").select { |_, forbidden| forbidden } }
    end

    def tag_tested_commits_only? = @values.fetch("tag-tested-commits-only", false)

    def tag_untested_commits? = @values["tag-tested-commits-only"] == false

    def winget = WinGet::Enrollment.read(@values)

    def tag_form
      mark = @values["tags-without-v"] ? "" : "v"
      (@values["breaking"] == "pre-release" ? PrereleaseForm : TagForm).new(mark:, branches:)
    end

    def sole(changelog) = SoleProject.new(changelog, version_files, tag_form)

    private

    def files_of(mapping, place, entries) = ProjectFiles.new(DeclaredFiles.of(mapping, place), entries, @reads)
  end
end
