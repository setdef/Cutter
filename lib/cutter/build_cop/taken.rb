# frozen_string_literal: true

require_relative "plain"

module Cutter
  module BuildCop
    class Taken
      # @dynamic decision
      attr_reader :decision

      def initialize(decision, problem)
        @decision = decision
        @problem = problem
      end

      def branch = @decision.branch

      def pending? = @problem ? true : @decision.pending?

      def problems = [@problem].compact

      def left
        # A report that leaves its branch red, and a problem whose work no
        # later run does by itself, are for a person.
        [(Plain.new(@decision.summary).to_s if @decision.stops?), *problems.select(&:left?).map(&:to_s)].compact
      end
    end
  end
end
