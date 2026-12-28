# frozen_string_literal: true

require_relative "../tag_prefix"
require_relative "printable"
require_relative "usage_error"

module Cutter
  module CommandLine
    class PackagesLayout
      def self.given(words) = (new(words.map { pair(it) }) if words.any?)

      def self.pair(word)
        prefix, changelog = word.split("=", 2)
        return [prefix.to_s, changelog] if changelog

        raise UsageError, "--package takes PREFIX=CHANGELOG, such as invoice/=gems/invoice/CHANGELOG.md, not #{word}"
      end

      def initialize(pairs)
        @pairs = pairs
      end

      def settings
        { "packages" => @pairs.map { |prefix, changelog| { "prefix" => prefix, "changelog" => changelog } } }
      end

      def named?
        # Each package needs a prefix of its own, which the packages setting
        # would take.
        @pairs.any? && prefix_counts.all? { |prefix, count| count == 1 && !TagPrefix.new(prefix).problem }
      end

      def choice
        pairs = @pairs.map { |prefix, changelog| "#{prefix} with #{Printable.name(changelog)}" }
        "packages apart: #{pairs.join(', ')}"
      end

      private

      def prefix_counts = @pairs.map(&:first).tally
    end
  end
end
