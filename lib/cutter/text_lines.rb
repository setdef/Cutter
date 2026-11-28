# frozen_string_literal: true

require_relative "changelog"

module Cutter
  class TextLines
    def initialize(text)
      @text = text
    end

    def to_a = @text.delete_prefix(Changelog::BYTE_ORDER_MARK).lines(chomp: true)

    def join(lines)
      ending = @text.include?("\r\n") ? "\r\n" : "\n"
      mark = @text.start_with?(Changelog::BYTE_ORDER_MARK) ? Changelog::BYTE_ORDER_MARK : ""
      "#{mark}#{lines.join(ending)}#{ending if @text.end_with?("\n")}"
    end
  end
end
