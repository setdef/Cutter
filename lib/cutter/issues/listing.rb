# frozen_string_literal: true

require_relative "marker"

module Cutter
  module Issues
    class Listing
      def initialize(issues)
        @issues = issues
      end

      def about(marker) = @issues.find { it.for?(marker) }

      def each_about(keys, &) = keys.filter_map { about(Marker.new(it)) }.each(&)
    end
  end
end
