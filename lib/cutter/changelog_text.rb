# frozen_string_literal: true

require_relative "change_group"
require_relative "changelog"
require_relative "changelog_layout"
require_relative "line_blocks"
require_relative "text_lines"

module Cutter
  class ChangelogText
    def initialize(text)
      @text = TextLines.new(text)
      @lines = @text.to_a
      @start = @lines.index { Changelog::UNRELEASED.match?(it) }
      @layout = nil
    end

    # @dynamic lines
    attr_reader :lines

    def problem = ("has no ## [Unreleased] heading" unless @start)

    def layout = @layout ||= ChangelogLayout.new(@lines, @start.to_i)

    def footer = @lines.drop(layout.footer)

    def groups
      headings = layout.visible.select { ChangeGroup::HEADING.match?(@lines.fetch(it)) }
      layout.unreleased.slice_before { headings.include?(it) }.map { @lines.values_at(*it).compact }
    end

    def rewritten(unreleased, footer)
      @text.join(LineBlocks.join([@lines[layout.head].to_a, *unreleased, @lines[layout.older].to_a, footer]))
    end
  end
end
