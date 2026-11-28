# frozen_string_literal: true

require_relative "changelog"
require_relative "changelog_footer"
require_relative "changelog_layout"
require_relative "line_blocks"
require_relative "text_lines"
require_relative "unreleased_section"

module Cutter
  class RecordedChangelog
    def initialize(text, record)
      @text = TextLines.new(text)
      @lines = @text.to_a
      @record = record
      @start = @lines.index { Changelog::UNRELEASED.match?(it) }
    end

    def problem = ("has no ## [Unreleased] heading" unless @start)

    def to_s
      layout = ChangelogLayout.new(@lines, @start.to_i)
      @text.join(LineBlocks.join([@lines[layout.head].to_a, unreleased(layout), @record.section,
                                  @lines[layout.older].to_a, footer(layout)]))
    end

    private

    def unreleased(layout)
      UnreleasedSection.new(@lines, layout.visible, layout.unreleased).without(@record.listed_texts)
    end

    def footer(layout) = ChangelogFooter.new(LineBlocks.trim(@lines.drop(layout.footer)), @record).lines
  end
end
