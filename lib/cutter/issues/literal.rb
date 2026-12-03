# frozen_string_literal: true

module Cutter
  module Issues
    class Literal
      TICKS = /`+/

      def initialize(text)
        @text = text
      end

      def span
        fence = fence(1)
        # A space inside each end, which Markdown takes off, keeps a backtick
        # at either end of the text from joining the fence.
        edge = @text.start_with?("`") || @text.end_with?("`") ? " " : ""
        "#{fence}#{edge}#{@text}#{edge}#{fence}"
      end

      def block
        fence = fence(3)
        "#{fence}text\n#{@text}\n#{fence}"
      end

      private

      def fence(least)
        # Longer than any run of backticks in the text, so that nothing in it
        # ends the code. GitHub links no mention, issue, or address in code,
        # so a name from the calling repository notifies nobody there.
        "`" * [least, @text.scan(TICKS).map(&:length).max.to_i + 1].max
      end
    end
  end
end
