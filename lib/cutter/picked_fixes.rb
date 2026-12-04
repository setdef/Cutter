# frozen_string_literal: true

require_relative "red_line"

module Cutter
  class PickedFixes
    def initialize(commits)
      # A fix that a commit of the line names, with the line that
      # `git cherry-pick -x` writes, is on the line, carried or reverted.
      @shas = commits.flat_map { it.message.scan(RedLine::PICKED).flatten }
    end

    def lacking(fixes) = fixes.reject { @shas.include?(it.sha) }
  end
end
