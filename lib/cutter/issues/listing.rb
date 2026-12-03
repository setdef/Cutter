# frozen_string_literal: true

require_relative "marker"

module Cutter
  module Issues
    class Listing
      def initialize(issues)
        @issues = issues
      end

      def about(marker) = @issues.find { it.for?(marker) }

      def each_about(keys, &)
        markers = keys.map { Marker.new(it) }
        @issues.select { |issue| markers.any? { issue.for?(it) } }.each(&)
      end
    end
  end
end
