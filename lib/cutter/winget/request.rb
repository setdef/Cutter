# frozen_string_literal: true

require_relative "../version"
require_relative "review"

module Cutter
  module WinGet
    class Request
      # @dynamic number, paths
      attr_reader :number, :paths

      def initialize(pull, paths)
        @number = pull.fetch("number")
        @url = pull.fetch("html_url")
        @review = Review.new(pull["labels"].to_a.map { it.fetch("name") })
        @paths = paths
      end

      def version = paths.filter_map { it[%r{/(\d+\.\d+\.\d+)/[^/]+\z}, 1] }.map { Version.parse(it) }.max

      def asks
        @review.asks.map { |label, hint| "Microsoft waits for you in #{self}, with the label #{label}: #{hint}" }
      end

      def adds?(other) = version == other

      def failed? = @review.passing.any?

      def renewed = Request.new({ "number" => number, "html_url" => to_s }, [])

      def to_s = @url
    end
  end
end
