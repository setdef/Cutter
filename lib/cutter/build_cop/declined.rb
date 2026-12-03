# frozen_string_literal: true

require_relative "later"
require_relative "refused"

module Cutter
  module BuildCop
    class Declined
      def self.problem(declined, later)
        said = declined.join("; ")
        declined.any?(&:rejected?) ? Refused.new("#{said}; #{Refused::SAME}") : Later.new("#{said}; #{later}")
      end

      def initialize(workflow, branch, answer, rejected:)
        @workflow = workflow
        @branch = branch
        @answer = answer
        @rejected = rejected
      end

      def to_s = "#{@answer}; #{@workflow} did not start on #{@branch}"

      def rejected? = @rejected
    end
  end
end
