# frozen_string_literal: true

module Cutter
  class Entry
    # A list item at the start of a line. An item further in belongs to the
    # entry before it.
    ITEM = /\A[-*+][ \t]+/
    # An entry runs on through blank lines and indented lines, and through
    # text right after a line of its own, as a Markdown list item does. A
    # heading, or text at the start of a line after a blank line, ends it.
    ENDING = /\n(?:[ \t]*\n)+(?=\S)|\n(?=#)/
    MARKER = "**Breaking:**"
    # Keep a Changelog's headings, each with the change an entry under it
    # makes by Semantic Versioning, unless it is marked breaking.
    HEADINGS = { "Added" => :minor, "Changed" => :minor, "Deprecated" => :minor, "Removed" => :major,
                 "Fixed" => :patch, "Security" => :patch }.freeze

    def self.read(heading, lines)
      own = lines.join("\n").split(ENDING, 2).first.to_s
      new(heading, own.gsub(/[ \t]+$/, "").rstrip.sub(ITEM, ""))
    end

    # @dynamic heading, text
    attr_reader :heading, :text

    def initialize(heading, text)
      @heading = heading
      @text = text
    end

    def change = @text.start_with?(MARKER) ? :major : HEADINGS.fetch(@heading)

    def to_s = "- #{@text}"
  end
end
