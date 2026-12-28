# frozen_string_literal: true

require_relative "job_lines"
require_relative "workflow_step"

module Cutter
  module CommandLine
    class WorkflowJob
      def initialize(id, given)
        @id = id
        @given = given
      end

      # @dynamic id
      attr_reader :id

      def kind = JobLines.kind(@given)

      def needs = [*@given["needs"]]

      def place = ["jobs", @id]

      def calls = [WorkflowStep.new(place, @given), *steps]

      def checkouts = steps.select(&:checkout?)

      def waits_for?(id) = needs.include?(id)

      def reads?(id) = checkouts.any? { it.ref.include?("needs.#{id}.") }

      private

      def steps
        [*@given["steps"]].each_with_index.filter_map do |step, at|
          WorkflowStep.new([*place, "steps", at], step) if step.is_a?(Hash)
        end
      end
    end
  end
end
