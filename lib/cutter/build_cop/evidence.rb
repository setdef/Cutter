# frozen_string_literal: true

require_relative "answer"
require_relative "shown"
require_relative "unshown"

module Cutter
  module BuildCop
    class Evidence
      def initialize(github, wanted, label)
        @github = github
        @wanted = wanted
        @label = label
      end

      def in(runs) = running(runs) || telling(runs) || Unshown.new

      private

      def running(runs) = runs.find { !it.ended? }&.then { newest(it) }

      def telling(runs)
        # A run that the build cop stopped once a job had passed still shows
        # that pass.
        runs.lazy.filter_map { answering(it) || settled(it) }.first
      end

      def answering(run) = newest(run).then { it if Answer.new(it, @wanted).complete? }

      def settled(run) = Shown.new(run.settled(@github, @label), @github).then { it if it.tells?(@wanted) }

      def newest(run) = Shown.new(run.latest(@label), @github)
    end
  end
end
