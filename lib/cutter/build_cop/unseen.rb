# frozen_string_literal: true

require_relative "bisected"
require_relative "report"

module Cutter
  module BuildCop
    class Unseen < Bisected
      def self.why(jobs)
        "The build cop has never seen its job #{jobs} pass in the runs it read, so it can't tell which commit broke " \
          "it, and reverts nothing for it."
      end

      def self.report(failure, jobs) = Report.new(failure, why(jobs))

      def initialize(decision, jobs)
        super(decision, [])
        @jobs = jobs
      end

      def summary = "#{super} #{Unseen.why(@jobs)}"

      def beside(step) = Unseen.new(decision.beside(step), @jobs)
    end
  end
end
