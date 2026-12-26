# frozen_string_literal: true

require "English"
require_relative "declined"
require_relative "../github/error"

module Cutter
  module BuildCop
    class Starts
      def initialize(github)
        @github = github
      end

      def call(workflows, branch, later)
        # What a refusal leaves: the branch is there, and a run of CI on it is
        # all that is missing. A later run starts it, unless GitHub refuses
        # the caller's setup in every run, as it does a workflow with no
        # `workflow_dispatch` trigger.
        declined = workflows.filter_map { decline(it, branch) }
        Declined.problem(declined, later) unless declined.empty?
      end

      private

      def decline(workflow, branch)
        @github.start_workflow(workflow, branch)
        nil
      rescue GitHub::Error
        Declined.new(workflow, branch, $ERROR_INFO.to_s, rejected: $ERROR_INFO.is_a?(GitHub::Rejected))
      end
    end
  end
end
