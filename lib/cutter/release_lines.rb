# frozen_string_literal: true

require_relative "release_line"

module Cutter
  class ReleaseLines
    def initialize(tips, project)
      @tips = tips
      @project = project
    end

    def below(released) = @tips.filter_map { |branch, tip| line(branch, tip) }.select { it.below?(released) }

    def line(branch, tip) = @project.line_version(branch)&.then { ReleaseLine.new(branch, tip, it, []) }
  end
end
