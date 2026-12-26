# frozen_string_literal: true

require_relative "tried"
require_relative "untried"
require_relative "../github/error"

module Cutter
  module BuildCop
    class Trial
      # @dynamic branch
      attr_reader :branch

      def initialize(branch, tries, workflow)
        @branch = branch
        @tries = tries
        @workflow = workflow
      end

      def start(github, starts, later)
        @branch.create(github)
        starts.call([@workflow], @branch.to_s, later)
      end

      def attempt(github)
        @branch.create(github)
        dispatch(github, @branch.to_s)
      end

      def running = @tries.running

      def fresh? = @tries.none?

      def left? = @branch.there? || @tries.going?

      def finish(github)
        @tries.cancel(github)
        @branch.delete(github)
      end

      def tried(github, jobs)
        run = @tries.settled(github)
        run ? Tried.new(self, run, github, jobs) : Untried.new(self, github)
      end

      private

      def dispatch(github, name)
        github.start_workflow(@workflow, name)
        nil
      rescue GitHub::Rejected
        github.delete_branch(name)
        raise
      end
    end
  end
end
