# frozen_string_literal: true

module Cutter
  module Homebrew
    class Description
      # What Homebrew's check refuses in a formula's description.
      LIMIT = 80
      ARTICLE = /\A(?:the|an?)\s+/i
      SYMBOL = /\p{So}\uFE0F?/
      # Homebrew takes these at the start of a description as they are.
      LOWERCASE = /\A(?:iOS|iPhone|macOS)\b/
      # What would end the string or start code in it.
      CODE = /["\\]|\#(?=[{$@])/

      def initialize(text, name)
        @text = text
        @name = name
      end

      def to_s
        words = trimmed(@text.gsub(Regexp.union(SYMBOL, CODE), "").gsub(/(c)ommand ?line/i, '\1ommand-line'))
        cut = trimmed(words[/\A.{1,#{LIMIT}}(?=\s|\z)/o].to_s)
        LOWERCASE.match?(cut) ? cut : cut.sub(/\A./, &:upcase)
      end

      private

      def trimmed(text)
        text.split.join(" ").sub(named, "").sub(ARTICLE, "").sub(/(?<!\betc)[.\s]+\z/, "")
      end

      def named
        letters = @name.delete("-").chars.map { Regexp.escape(it) }.join('[\s-]?')
        /\A(?:(?:the|an?)\s+)?#{letters}\b[\s:,–—-]*/i
      end
    end
  end
end
