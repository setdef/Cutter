# frozen_string_literal: true

require_relative "../lib/cutter/changelog"
require_relative "yanked_headings"

class DatedEdit
  MESSAGE = "changes a dated section of CHANGELOG.md. A dated section is never edited, except to add `[YANKED]` to " \
            "the end of its heading: move the entry to `## [Unreleased]`."

  def initialize(before, after, recorded)
    @before = before
    @after = after
    @recorded = recorded
    @added = after.take([after.size - before.size, 0].max)
  end

  def problem = (MESSAGE unless @before == @after || recording? || YankedHeadings.new(@before, @after).only?)

  private

  def recording? = @recorded&.then { |version| above_older?(version) } || false

  def above_older?(version) = @after.drop(@added.size) == @before && release_section?(version)

  def release_section?(version)
    heading = /\A## \[#{Regexp.escape(version)}\](?:\s|\z)/
    @added.first.to_s.match?(heading) && @added.one? { Cutter::Changelog::SECTION_END.match?(it) }
  end
end
