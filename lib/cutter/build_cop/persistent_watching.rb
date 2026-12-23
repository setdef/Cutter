# frozen_string_literal: true

require_relative "watch"
require_relative "../github/error"

module Cutter
  module BuildCop
    class PersistentWatching
      def initialize(github, timer)
        @github = github
        @timer = timer
      end

      def problem = @github.problem

      def file(path, commit) = persisting { @github.file(path, commit) }

      def started(workflow, since) = persisting { @github.started(workflow, since) }

      # A start that GitHub answered with a 5xx may have started a run. A
      # second one does no harm: a build cop run keeps no state.
      def start_workflow(workflow, ref) = persisting { @github.start_workflow(workflow, ref) }

      def ended?(run)
        @github.ended?(run)
      rescue GitHub::Error
        raise if GitHub::Error.caught.repeats?

        # The watch looks again after its pause, and at its limit starts the
        # build cop whether or not this look got an answer.
        false
      end

      private

      def persisting
        yield
      rescue GitHub::Error
        raise if GitHub::Error.caught.repeats? || @timer.over?

        @timer.pause(Watch::INTERVAL)
        retry
      end
    end
  end
end
