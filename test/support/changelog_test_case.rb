# frozen_string_literal: true

require "cutter/changelog"
require "support/invoice_changelog"

class ChangelogTestCase < Minitest::Test
  EXAMPLE = InvoiceChangelog::TAGGED

  def initialize(name)
    super
    @unreleased = "## [Unreleased]\n\n"
    @changelog = Cutter::Changelog.new(EXAMPLE)
  end

  private

  def read(markdown) = @changelog = Cutter::Changelog.new(markdown)

  def under(heading, entries) = read("#{@unreleased}### #{heading}\n\n#{entries}")

  def texts = @changelog.changes.map(&:text)

  def notes = @changelog.changes.notes

  def problem = @changelog.problem

  def problems = @changelog.problems

  def problem_lines = @changelog.located_problems.map(&:line)

  def after(version) = @changelog.changes.version_after(version&.then { Cutter::Version.parse(it) }).to_s
end
