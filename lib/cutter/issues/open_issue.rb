# frozen_string_literal: true

require_relative "marker"

module Cutter
  module Issues
    class OpenIssue
      # @dynamic body
      attr_reader :body

      def initialize(number:, url:, body:)
        @number = number
        @url = url
        @body = body
      end

      def to_s = @url

      def for?(marker) = Marker.read(@body) == marker.to_s

      def edit(tracker, body) = tracker.edit(@number, body)

      def close(tracker, run) = tracker.close(@number, "#{@body}\n\n#{run} found the work done or the cause gone.")
    end
  end
end
