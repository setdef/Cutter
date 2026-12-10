# frozen_string_literal: true

module Cutter
  class Entry
    MARKER = "**Breaking:**"
    # From the least a change can raise a version to the most.
    ORDER = %i[patch minor major].freeze
    # Keep a Changelog's headings, each with the change an entry under it
    # makes by Semantic Versioning, unless it is marked breaking.
    HEADINGS = { "Added" => :minor, "Changed" => :minor, "Deprecated" => :minor, "Removed" => :major,
                 "Fixed" => :patch, "Security" => :patch }.freeze

    # @dynamic heading, text
    attr_reader :heading, :text

    def initialize(heading, text)
      @heading = heading
      @text = text
    end

    def change = @text.start_with?(MARKER) ? :major : HEADINGS.fetch(@heading)

    def rank = ORDER.index(change).to_i

    def kept_as?(later) = text == later.text && rank >= later.rank

    def first_line = @text.lines.first.to_s.chomp

    def to_s = "- #{@text}"
  end
end
