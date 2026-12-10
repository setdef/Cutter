# frozen_string_literal: true

require_relative "backports"
require_relative "declared_files"
require_relative "sole_project"
require_relative "tag_form"

module Cutter
  class FileOnlySettings
    def initialize(values = {})
      @values = values
      @version_files = nil
    end

    def backports = Backports.read(@values["backports"].to_h)

    def version_files = @version_files ||= DeclaredFiles.of(@values)

    def tag_form
      mark = @values["tags-without-v"] ? "" : "v"
      @values["breaking"] == "pre-release" ? PrereleaseForm.new(mark:) : TagForm.new(mark:)
    end

    def sole(changelog) = SoleProject.new(changelog, version_files, tag_form)
  end
end
