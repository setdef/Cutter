# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandStableTest < CommandTestCase
  RELEASED = InvoiceRepository::RELEASED
  # acme/invoice once v2.0.0 is published and recorded on trunk.
  RECORDED = { trunk: [RELEASED, SHA], tags: { "v1.0.0" => RELEASED, "v2.0.0" => SHA }, releases: %w[v1.0.0 v2.0.0],
               files: { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
                        ["CHANGELOG.md", SHA] => InvoiceChangelog::TAGGED,
                        ["CHANGELOG.md", "trunk"] => "## [Unreleased]\n\n## [2.0.0] - 2026-11-28\n" } }.freeze

  DONE = "::notice::GitHub has a release v2.0.0 already, and its record is finished, so this run has nothing " \
         "left to do\n"

  def test_goes_on_to_move_stable_when_the_recorded_release_is_the_highest_and_stable_lags
    @github = FakeGitHub.new(jobs: PASSED, **RECORDED, stable: RELEASED)

    assert_equal [0, "commit=#{SHA}\nversion=2.0.0\ntag=v2.0.0\npublished=false\nrecord=true\n"], [released, outputs]
  end

  def test_says_in_the_summary_that_it_goes_on_to_move_stable
    @github = FakeGitHub.new(jobs: PASSED, **RECORDED)
    released

    assert_equal "GitHub has published v2.0.0 of #{SHA}, and trunk's changelog records it, but stable doesn't " \
                 "point at it, so Cutter moves stable.\n", summary
  end

  def test_has_nothing_to_do_when_stable_points_at_the_recorded_release
    @github = FakeGitHub.new(jobs: PASSED, **RECORDED, stable: SHA)

    assert_equal [0, DONE], [released, annotations]
  end

  def test_has_nothing_to_do_when_a_higher_release_is_published
    tags = { **RECORDED.fetch(:tags), "v3.0.0" => "c" * 40 }
    @github = FakeGitHub.new(jobs: PASSED, **RECORDED, tags:, releases: %w[v1.0.0 v2.0.0 v3.0.0])

    assert_equal [0, DONE], [released, annotations]
  end

  private

  def released = run_with("GITHUB_REF_NAME" => "v2.0.0")
end
