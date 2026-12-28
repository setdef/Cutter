# frozen_string_literal: true

module Cutter
  module CommandLine
    class WorkflowStep
      CHECKOUT = %r{\Aactions/checkout@}
      # A call of one of Cutter's workflows, or its action for PyPI.
      PIN = %r{\A(?i:setdef/cutter)/\S+@(?<ref>\S+)\z}

      def initialize(place, given)
        # A step of a job, or a job that calls a workflow, which has `uses` too.
        @place = place
        @given = given
      end

      # @dynamic place
      attr_reader :place

      def pin = PIN.match(uses)&.[](:ref)

      def checkout?
        # A checkout of another repository has nothing to do with the release.
        CHECKOUT.match?(uses) && !inputs.key?("repository")
      end

      def ref = inputs["ref"].to_s

      private

      def uses = @given["uses"].to_s

      def inputs
        given = @given["with"]
        given.is_a?(Hash) ? given : {}
      end
    end
  end
end
