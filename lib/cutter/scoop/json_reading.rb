# frozen_string_literal: true

require "json"
require_relative "json_node"
require_relative "json_words"

module Cutter
  module Scoop
    class JsonReading
      MARK = "\uFEFF"
      # What reads each value that holds others, by the mark it starts with.
      HOLDERS = { "{" => :object, "[" => :list }.freeze

      def self.of(text)
        # Ruby's parser says whether the text is JSON, so the words alone are
        # read after it.
        JSON.parse(text.delete_prefix(MARK))
        new(JsonWords.new(text)).value
      rescue JSON::ParserError, EncodingError, ArgumentError
        nil
      end

      def initialize(words)
        @words = words
      end

      def value
        word = @words.take
        holder = HOLDERS[word.text] or return JsonNode.of(word)
        JsonNode.new(send(holder), word.start, 0)
      end

      private

      def object = @words.separated("}") { member }.to_h

      def list = @words.separated("]") { value }

      def member
        key = value.value
        # The colon.
        @words.take
        [key, value]
      end
    end
  end
end
