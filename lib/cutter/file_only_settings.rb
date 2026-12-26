# frozen_string_literal: true

require_relative "backports"
require_relative "build_cop/file_settings"
require_relative "declared_files"
require_relative "project_files"
require_relative "read_once"
require_relative "sole_project"
require_relative "tag_form"

module Cutter
  class FileOnlySettings
    def initialize(values = {})
      @values = values
      @reads = ReadOnce.new
    end

    def backports = Backports.read(@values["backports"].to_h)

    def per_push_workflow = BuildCop::FileSettings.new(@values["build-cop"].to_h).per_push_workflow

    def version_files(values = @values) = ProjectFiles.new(DeclaredFiles.of(values), @reads)

    def tag_form
      mark = @values["tags-without-v"] ? "" : "v"
      @values["breaking"] == "pre-release" ? PrereleaseForm.new(mark:) : TagForm.new(mark:)
    end

    def sole(changelog) = SoleProject.new(changelog, version_files, tag_form)
  end
end
