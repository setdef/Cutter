# frozen_string_literal: true

require_relative "../lib/cutter/changelog"
require_relative "../lib/cutter/dated_sections"
require_relative "../lib/cutter/version"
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

  def above_older?(version) = @after.drop(@added.size) == @before && release_sections?(version)

  def release_sections?(version)
    # The record of a patch on a release branch adds, below the patch's
    # section, one for each earlier release that the branch's changelog
    # lacks: the branch is cut before the commit that records its release.
    versions = Cutter::DatedSections.new(@added, Cutter::Changelog::SECTION_END).versions
    @added.first.to_s.start_with?("## [#{version}]") && versions.size == headings && newest_first?(versions)
  end

  def headings = @added.count { Cutter::Changelog::SECTION_END.match?(it) }

  def newest_first?(versions) = versions.map { Cutter::Version.parse(it) }.then { it == it.sort.reverse }
end
