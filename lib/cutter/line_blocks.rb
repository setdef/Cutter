# frozen_string_literal: true

module Cutter
  module LineBlocks
    def self.join(blocks)
      kept = blocks.map { trim(it) }.reject(&:empty?)
      kept.inject { |all, block| [*all, "", *block] } || []
    end

    def self.trim(lines)
      text = ->(line) { !blank?(line) }
      first = lines.index(&text)
      first ? lines[first..lines.rindex(&text)].to_a : []
    end

    def self.blank?(line) = line.strip.empty?
  end
end
