# frozen_string_literal: true

require_relative "project"
require_relative "project_files"
require_relative "tag_form"

module Cutter
  class SoleProject
    def initialize(changelog, version_files = ProjectFiles.new, form = TagForm.new)
      @project = Project.new(changelog, version_files, form)
    end

    def problem = nil

    def to_a = [@project]

    def followed_by_stable = [@project]

    def of_tag(_name) = @project

    def of_branch(_name) = []
  end
end
