# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Bisect < Decision
      def initialize(failure, commits)
        super(failure)
        @commits = commits
      end

      def action = "bisect"

      def summary
        branch = failure.branch
        shorts = @commits.map(&:short)
        said("It tested #{shorts.size} commits since the last passing run, from #{shorts.first} to #{shorts.last}, " \
             "and one of them broke #{branch}. The build cop would bisect them to find it, and this version of it " \
             "doesn't bisect, so #{branch} stays red until a person fixes it.")
      end

      def stops? = true
    end
  end
end
