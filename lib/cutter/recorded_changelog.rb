# frozen_string_literal: true

require_relative "changelog"
require_relative "changelog_footer"
require_relative "changelog_text"
require_relative "line_blocks"
require_relative "unreleased_section"

module Cutter
  class RecordedChangelog
    def initialize(text, record)
      @text = text
      @unreleased_entries = nil
      @changelog = ChangelogText.new(text)
      @record = record
    end

    def problem = @changelog.problem

    def unreleased_entries = @unreleased_entries ||= Changelog.new(@text).changes

    def to_s = @changelog.rewritten([unreleased, @record.section], footer)

    private

    def unreleased
      layout = @changelog.layout
      listed = @record.listed_texts(unreleased_entries)
      UnreleasedSection.new(@changelog.lines, layout.visible, layout.unreleased).without(listed)
    end

    def footer = ChangelogFooter.new(LineBlocks.trim(@changelog.footer), @record).lines
  end
end
