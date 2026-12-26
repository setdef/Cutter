# frozen_string_literal: true

require_relative "answer"
require_relative "answered"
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
        case shown
        when Unshown then Untried.new(self, shown, jobs)
        else judged(shown, jobs)
        end
      end

      private

      def judged(shown, jobs)
        answer = Answer.new(shown, jobs.failed)
        return Answered.new(self, shown, answer) if answer.complete?

        shown.told? ? Tried.new(self, shown, jobs) : Untried.new(self, shown, jobs)
      end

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
