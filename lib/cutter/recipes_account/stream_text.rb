# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class StreamText
      def initialize(stream)
        # Read as the program writes it, or a full pipe would hold it up.
        @reading = Thread.new { stream.binmode.read.force_encoding(Encoding::UTF_8) }
      end

      def within(seconds)
        # A program that the one with the stream, or a wrapper around it,
        # started may still hold the stream open.
        return @reading.value.to_s if @reading.join(seconds)

        @reading.kill
        ""
      end
    end
  end
end
