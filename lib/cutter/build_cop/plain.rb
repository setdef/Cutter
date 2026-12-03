# frozen_string_literal: true

module Cutter
  module BuildCop
    class Plain
      # A backslash's escape, the bold the summary puts on a branch's name,
      # and a link the summary makes, whose text is the build cop's own.
      MARKUP = /\\.|\*\*|\[[^\]\\]*\]\([^)\s]*\)/m
      ESCAPED = /\A\\(.)\z/m
      LINK = /\A\[(.*)\]\((.*)\)\z/m
      BOLD = /\A\*\*\z/

      def initialize(markdown)
        @markdown = markdown
      end

      def to_s
        # One pass from the left, so that an escaped `*` or `[` from a name
        # stays the text it was.
        @markdown.gsub(MARKUP) { it.sub(ESCAPED, '\1').sub(LINK, '\1 (\2)').sub(BOLD, "") }
      end
    end
  end
end
