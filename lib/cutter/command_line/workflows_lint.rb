# frozen_string_literal: true

require_relative "workflow_calls"
require_relative "workflow_lint"

module Cutter
  module CommandLine
    class WorkflowsLint
      def initialize(root)
        @workflows = WorkflowCalls.of(root, "lint").map { WorkflowLint.new(it) }
      end

      def names = @workflows.select(&:ours?).map(&:name)

      def findings
        # Every job goes by the release that the first one pins.
        pin = @workflows.flat_map(&:pins).first&.pin
        [*@workflows.flat_map(&:findings), *@workflows.flat_map { it.unlike(pin) }]
      end
    end
  end
end
