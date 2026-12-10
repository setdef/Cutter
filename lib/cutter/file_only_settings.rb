# frozen_string_literal: true

require_relative "backports"
require_relative "declared_files"
require_relative "declared_line"
require_relative "declared_project"
require_relative "project"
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

    def version_from? = @values.key?("version-from")

    def tag_form = TagForm.new(mark:)

    def sole(changelog) = SoleProject.new(project(changelog))

    private

    def mark = @values["tags-without-v"] ? "" : "v"

    def project(changelog)
      declaration = @values["version-from"]
      return Project.new(changelog, version_files, tag_form) unless declaration

      DeclaredProject.new(changelog, DeclaredLine.new(declaration), mark)
    end
  end
end
