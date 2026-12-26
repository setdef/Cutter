# frozen_string_literal: true

require_relative "tried"
require_relative "untried"

module Cutter
  module BuildCop
    class Trial
      # The start of the name of each branch the build cop pushes to try a
      # commit.
      PREFIX = "bisect/"

      # @dynamic commit
      attr_reader :commit

      def initialize(commit, runs, followed, branched:)
        @commit = commit
        @runs = runs
        @followed = followed
        @branched = branched
      end

      def branch = "#{PREFIX}#{@commit}"

      def short = @commit[0, 7].to_s

      def place = "on `#{branch}`, which tests #{short}"

      def branched? = @branched

      def shown = "`#{branch}`"

      def create(github) = @branched || push(github)

      def start(starts, later) = starts.call([@followed.workflow], branch, later)

      def running = @runs.find { !it.ended? }

      def tried(github, jobs)
        run = settled(github)
        run ? Tried.new(self, run, github, jobs) : Untried.new(self)
      end

      class WithApp < Trial
        def shown = "#{super} with the GitHub App's token"

        private

        def push(github) = github.create_branch_with_app(branch, commit)
      end

      private

      def push(github) = github.create_branch(branch, @commit)

      def settled(github) = running ? nil : @runs.lazy.map { it.settled(github, @followed.label) }.find(&:counted?)
    end
  end
end
