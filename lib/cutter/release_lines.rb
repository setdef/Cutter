# frozen_string_literal: true

require_relative "release_line"

module Cutter
  class ReleaseLines
    def initialize(github, project)
      @github = github
      @project = project
    end

    def below(released)
      # A line lives while its branch exists, so the branches are the lines,
      # each of a minor version from 1.0.0 on that a newer minor came after.
      lines = @github.line_tips(@project.line_prefix).filter_map { |branch, tip| line(branch, tip) }
      lines.select { it.below?(released) }
    end

    def line(branch, tip) = @project.line_version(branch)&.then { ReleaseLine.new(branch, tip, it) }
  end
end
