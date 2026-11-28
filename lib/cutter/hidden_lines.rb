# frozen_string_literal: true

require_relative "hidden_block"

module Cutter
  class HiddenLines
    def initialize
      @block = nil
    end

    def hide?(line)
      open = @block
      @block = open ? (open unless open.closed_by?(line)) : HiddenBlock.opened_by(line)
      [open, @block].any? || HiddenBlock::COMMENT_OF_ONE_LINE.match?(line)
    end
  end
end
