# frozen_string_literal: true

require_relative "tried"
require_relative "untried"
require_relative "../github/error"

module Cutter
  module BuildCop
    class Trial
      # @dynamic branch, tries
      attr_reader :branch, :tries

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
        dispatch(github)
      end

      def since(time) = Trial.new(@branch, @tries.since(time), @workflow)

      def spent? = @tries.spent?

      def left? = @branch.there? || @tries.going?

      def finish(github)
        @branch.stop(github, @tries.going)
        @branch.delete(github)
      end

      def tried(github, jobs)
        shown = @tries.shown(github, jobs.failed)
        shown.run&.attempt&.told? ? Tried.new(self, shown, jobs) : Untried.new(self, shown, jobs)
      end

      private

      def dispatch(github)
        github.start_workflow(@workflow, @branch.to_s)
        nil
      rescue GitHub::Rejected
        @branch.delete(github)
        raise
      end
    end
  end
end
