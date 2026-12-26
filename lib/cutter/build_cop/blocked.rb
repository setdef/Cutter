# frozen_string_literal: true

require_relative "outside"
require_relative "stalled"

module Cutter
  module BuildCop
    class Blocked
      def initialize(failure, tried)
        @failure = failure
        @tried = tried
      end

      def decision = @tried.looks.decision(@failure) { |over| over ? report.over : report }

      private

      def report
        short = @tried.short
        Outside.new(@failure, "#{short} #{@tried.fault}, #{Stalled::RESULT}", short)
      end
    end
  end
end
