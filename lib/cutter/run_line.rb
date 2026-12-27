# frozen_string_literal: true

module Cutter
  class RunLine
    def initialize(project, branch)
      @project = project
      @branch = branch
    end

    def line? = line ? true : false

    def problem(tag)
      # A line below 1.0.0 may begin at a commit that trunk has too, where
      # the changelog calls for what trunk releases next. From 1.0.0 on, a
      # run for a line releases that as a run for trunk does.
      line = self.line
      return if !line || line.stable? || tag.release_branch == @branch

      "a run for #{@branch} releases only patches of #{line.line_name.delete_prefix('release/')}"
    end

    private

    def line = @project.line_version(@branch)
  end
end
