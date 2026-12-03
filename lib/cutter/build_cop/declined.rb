# frozen_string_literal: true

module Cutter
  module BuildCop
    class Declined
      def initialize(workflow, branch, answer)
        @workflow = workflow
        @branch = branch
        @answer = answer
      end

      def to_s = "#{@answer}; #{@workflow} did not start on #{@branch}"
    end
  end
end
