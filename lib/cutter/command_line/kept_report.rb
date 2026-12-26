# frozen_string_literal: true

module Cutter
  module CommandLine
    class KeptReport
      def initialize(counts = [], places = nil)
        @counts = counts
        @places = places
      end

      def to_h = { entries: @counts.map(&:to_h), places: @places&.map(&:to_h) }

      def places = @places.to_a.map(&:to_s)

      def counts = @counts.map(&:to_s)
    end
  end
end
