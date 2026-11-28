# frozen_string_literal: true

require "cutter/changelog"

# The tests of what Cutter reads in a changelog. Each test reads one
# changelog, and asks about it.
class ChangelogTestCase < Minitest::Test
  EXAMPLE = <<~MARKDOWN
    ## [Unreleased]

    ### Added

    - `invoice export` writes a CSV file.

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN

  def initialize(name)
    super
    @unreleased = "## [Unreleased]\n\n"
    @changelog = Cutter::Changelog.new(EXAMPLE)
  end

  private

  def read(markdown) = @changelog = Cutter::Changelog.new(markdown)

  # Reads a changelog whose one heading under Unreleased is `heading`, with
  # `entries`, its Markdown, under it.
  def under(heading, entries) = read("#{@unreleased}### #{heading}\n\n#{entries}")

  def texts = @changelog.changes.map(&:text)

  def notes = @changelog.changes.notes

  def problem = @changelog.problem

  # Returns the version the changelog calls for after `version`, or for a
  # first release when `version` is nil.
  def after(version) = @changelog.changes.version_after(version&.then { Cutter::Version.parse(it) }).to_s
end
