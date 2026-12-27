# frozen_string_literal: true

require "json"
require_relative "../recipes/edit"

module Cutter
  module Scoop
    class JsonNode
      def self.of(word)
        text = word.text
        new(JSON.parse(text.dup.force_encoding(Encoding::UTF_8)), word.start, text.bytesize)
      end

      def initialize(value, start, length)
        @value = value
        @start = start
        @length = length
      end

      # @dynamic value
      attr_reader :value

      def [](key) = (value[key] if value.is_a?(Hash))

      def items = value.is_a?(Array) ? value : [self]

      def text = value.to_s

      def restated
        other = yield(text)
        other == text ? [] : [edit(other)]
      end

      def edit(other)
        # Between the quotes, which stay.
        Recipes::Edit.new(@start + 1, @length - 2, JSON.generate(other)[1...-1].to_s)
      end
    end
  end
end
