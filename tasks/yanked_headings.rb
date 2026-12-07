# frozen_string_literal: true

class YankedHeadings
  # Keep a Changelog marks a release that broke what its version promised
  # by adding this to the end of its dated heading, and nothing else.
  MARK = " [YANKED]"
  DATED = /\A## \[[^\]]+\] - \d{4}-\d{2}-\d{2}\z/

  def initialize(before, after)
    @before = before
    @after = after
  end

  def only?
    @before.size == @after.size &&
      @before.zip(@after).all? { |old, new| old == new || (DATED.match?(old) && new == "#{old}#{MARK}") }
  end
end
