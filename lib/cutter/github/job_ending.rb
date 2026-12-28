# frozen_string_literal: true

require_relative "../build_cop/attempt"

module Cutter
  module GitHub
    class JobEnding
      # The step of Cutter's release job that says GitHub failed it, in
      # release.yml.
      LEFT = "Leave the rest to the build cop"

      def initialize(json)
        @json = json
        @steps = json["steps"].to_a
      end

      def kind
        return :stranded if left?
        return :failed if BuildCop::Attempt::FAILED.include?(@json["conclusion"])

        # GitHub cancels a job that no runner took, which has no steps and no
        # runner's name. It also cancels the rest of a matrix once one of its
        # jobs fails, and a job that ran past its time limit.
        @steps.any? || !@json["runner_name"].to_s.empty? ? :canceled : :stranded
      end

      private

      def left? = @steps.any? { it["name"] == LEFT && it["conclusion"] == "failure" }
    end
  end
end
