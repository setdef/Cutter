# frozen_string_literal: true

require_relative "bisected"
require_relative "outside"

module Cutter
  module BuildCop
    class Lasting
      def initialize(failure, finding, tried)
        @failure = failure
        @finding = finding
        @tried = tried
      end

      def decision
        @tried.looks.decision(@failure) { |over| over ? Bisected.new(report.over, @finding.trials) : report }
      end

      private

      def report = Outside.new(@failure, @finding.outside(@tried), @tried.short, commit: @finding.commit)
    end
  end
end
