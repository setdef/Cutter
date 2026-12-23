# frozen_string_literal: true

require_relative "line_span"

module Cutter
  module BuildCop
    class Hunk
      # Matches the first line of a hunk. With no lines of context, every other
      # line of a hunk starts with `+`, `-`, or `\`.
      HEADER = /\A@@ -(\S+) \+(\S+) @@/

      def self.all(diff)
        diff.lines.filter_map { HEADER.match(it) }.map { new(LineSpan.at(it[1].to_s), LineSpan.at(it[2].to_s)) }
      end

      def initialize(removed, added)
        @removed = removed
        @added = added
      end

      # @dynamic removed, added
      attr_reader :removed, :added

      def growth = @added.size - @removed.size

      def above?(span) = @removed.above?(span)

      def clear_of?(span) = above?(span) || span.above?(@removed)

      def reach
        # Lines a commit only added come out whatever stands beside them. Lines
        # it changed or removed go back only where git would merge them, with an
        # unchanged line on each side.
        @removed.empty? ? @added : @added.widened
      end
    end
  end
end
