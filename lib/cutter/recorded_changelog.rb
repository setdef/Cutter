# frozen_string_literal: true

require_relative "changelog"
require_relative "changelog_footer"
require_relative "changelog_text"
require_relative "line_blocks"
require_relative "listed_texts"
require_relative "unreleased_section"

module Cutter
  class RecordedChangelog
    def initialize(text, record, commit)
      changelog = Changelog.new(text)
      @match = record.match(changelog.changes, commit)
      @changelog = ChangelogText.new(text)
      @records = record.with_missing(changelog)
    end

    def problem = @changelog.problem

    def doubt(changelog) = @match.doubt(@records.fetch(0).tag, changelog).taken

    def to_s = @changelog.rewritten([unreleased, *@records.map(&:section)], footer)

    private

    def unreleased
      layout = @changelog.layout
      listed = ListedTexts.new(@match.released)
      UnreleasedSection.new(@changelog.lines, layout.visible, layout.unreleased).without(listed)
    end

    def footer = ChangelogFooter.new(LineBlocks.trim(@changelog.footer), @records).lines
  end
end
