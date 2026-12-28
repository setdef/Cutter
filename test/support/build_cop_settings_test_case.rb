# frozen_string_literal: true

require "support/build_cop_issues_test_case"
require "support/settings_ci"
require "support/tokenless_ci"

class BuildCopSettingsTestCase < BuildCopIssuesTestCase
  TITLE = "The build cop's setup stops every run"
  FILE = ".config/cutter.yml"
  # A day before the run, which began at seven past three on the afternoon of
  # 2026-11-28 in UTC.
  DAY = Time.utc(2026, 11, 27, 15, 7, 0)

  def initialize(name)
    super
    @github = nil
  end

  private

  def with_file(text, branches = { "trunk" => held.fetch(:runs) })
    @github = SettingsCI.new(**held, runs: branches, settings: text)
  end

  def listed = github.requests.grep(FakeCI::Listed)

  def since = listed.first.since

  def workflows = listed.map(&:workflow).sort
end
