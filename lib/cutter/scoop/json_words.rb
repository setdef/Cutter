# frozen_string_literal: true

module Cutter
  module Scoop
    class JsonWords
      # Every word of a JSON text: a string, a mark, or a number or name.
      APART = /("(?:[^"\\]|\\.)*"|[{}\[\]:,]|[^\s{}\[\]:,"]+)/n
      # What is between two words: spaces, or the mark that some editors on
      # Windows write at the start of a file.
      BLANK = /\A(?:\s|\xEF\xBB\xBF)*\z/n

      # A word, with the place of its first byte.
      Word = Data.define(:text, :start)

      def initialize(text)
        place = 0
        # As bytes, so that the pieces between the words count too.
        pieces = text.b.split(APART).map do |piece|
          Word.new(piece, place).tap { place += piece.bytesize }
        end
        @words = pieces.reject { BLANK.match?(it.text) }
      end

      def take = @words.shift

      def separated(closing)
        # Takes a list's words, and yields at each of its items.
        Enumerator.new do |found|
          until ahead?(closing)
            found << yield
            take if ahead?(",")
          end
          take
        end.to_a
      end

      private

      def ahead?(mark) = @words.fetch(0).text == mark
    end
  end
end
