# frozen_string_literal: true

require_relative "failure"
require_relative "run_outcome"

module Cutter
  module BuildCop
    class Maker
      def initialize(guarded, commit, clones)
        @guarded = guarded
        @commit = commit
        @clones = clones
      end

      def branch = @guarded.name

      def clone = @clones.of(branch)

      def here? = listed || File.dirname(runs.first.url) == File.dirname(@commit.maker) ? true : false

      def listed = runs.of(@commit.maker_id)

      def run(github) = listed || github.run(@commit.maker_id)

      def going?(github)
        run = run(github)
        run ? !run.ended? : false
      end

      def outcome(run, github)
        settled = @guarded.settle(run, github)
        RunOutcome.new(Failure.new(@guarded, settled, github, @clones))
      end

      private

      def runs = @guarded.runs
    end
  end
end
