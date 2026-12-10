# frozen_string_literal: true

require_relative "project"
require_relative "tag_form"
require_relative "undeclared_files"

module Cutter
  class SoleProject
    def initialize(changelog, version_files = UndeclaredFiles.new, form = TagForm.new)
      @project = Project.new(changelog, version_files, form)
    end

    def problem = nil

    def to_a = [@project]

    def of_tag(_name) = @project

    def of_branch(_name) = []

    def release_branches = []
  end
end
