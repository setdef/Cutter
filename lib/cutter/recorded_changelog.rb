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
      @match = record.match(Changelog.new(text).changes, commit)
      @changelog = ChangelogText.new(text)
      @record = record
    end

    def problem = @changelog.problem

    def doubt(changelog) = @match.doubt(@record.tag, changelog).taken

    def to_s = @changelog.rewritten([unreleased, @record.section], footer)

    private

    def unreleased
      layout = @changelog.layout
      listed = ListedTexts.new(@match.released)
      UnreleasedSection.new(@changelog.lines, layout.visible, layout.unreleased).without(listed)
    end

    def footer = ChangelogFooter.new(LineBlocks.trim(@changelog.footer), @record).lines
  end
end
