# frozen_string_literal: true

module Cutter
  class RewrittenText
    # A version that stood where another was written.
    ANY = '\d[0-9A-Za-z.+-]*'

    def initialize(before, after)
      @before = before.b.lines
      @after = after.b.lines
    end

    def only?(versions)
      # Whether nothing but some of `versions` was written over others.
      written = Regexp.union(versions)
      @before.size == @after.size && @before.zip(@after).all? do |old, new|
        old == new || RewrittenText.line(new.to_s, written).match?(old.to_s)
      end
    end

    def self.line(text, written)
      # The line's text between its versions, which stays as it was. A line
      # with none of them matches itself alone.
      Regexp.new("\\A#{text.split(written, -1).map { Regexp.escape(it) }.join(ANY)}\\z", Regexp::NOENCODING)
    end
  end
end
