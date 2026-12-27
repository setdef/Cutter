# frozen_string_literal: true

module Cutter
  module Recipes
    class Edit
      def self.all(text, edits)
        # From the end on, so that no edit moves the place of the next.
        edits.sort_by(&:start).reverse.reduce(text.b) { |bytes, edit| edit.in(bytes) }.force_encoding(text.encoding)
      end

      def self.without_line(text, place)
        bytes = text.b
        start = bytes.rindex("\n", place)&.succ || 0
        new(start, (bytes.index("\n", place)&.succ || bytes.bytesize) - start, "")
      end

      def initialize(start, length, text)
        @start = start
        @length = length
        @text = text
      end

      # @dynamic start
      attr_reader :start

      def in(bytes) = bytes.byteslice(0, start).to_s + @text.b + bytes.byteslice((start + @length)..).to_s
    end
  end
end
