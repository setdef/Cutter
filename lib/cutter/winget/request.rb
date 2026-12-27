# frozen_string_literal: true

require_relative "../version"
require_relative "fate"
require_relative "review"

module Cutter
  module WinGet
    class Request
      # @dynamic paths
      attr_reader :paths

      def initialize(pull, paths = [])
        @pull = pull
        @paths = paths
      end

      def number = @pull.fetch("number")

      def to_s = @pull.fetch("html_url")

      def fate = Fate.new(@pull, labels)

      def version = paths.filter_map { it[%r{/(\d+\.\d+\.\d+)/[^/]+\z}, 1] }.map { Version.parse(it) }.max

      def adds?(other) = version == other

      def failed? = review.passing.any?

      def asks
        review.asks.map { |label, hint| "Microsoft waits for you in #{self}, with the label #{label}: #{hint}" }
      end

      def with(paths) = Request.new(@pull, paths)

      def renewed = Request.new(@pull.except("labels"))

      private

      def labels = @pull["labels"].to_a.map { it.fetch("name") }

      def review = Review.new(labels)
    end
  end
end
