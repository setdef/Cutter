# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/later_commit"

class ReleaseCommandBranchStableTest < CommandTestCase
  RELEASED = InvoiceRepository::RELEASED
  CHANGELOG = InvoiceChangelog::RECORDED.sub("0.4.0", "2.0.0")
  # acme/invoice once v2.0.0 is published and recorded on trunk, with a
  # commit after it.
  RECORDED = { trunk: [RELEASED, SHA, LaterCommit::SHA], tags: { "v1.0.0" => RELEASED, "v2.0.0" => SHA },
               releases: %w[v1.0.0 v2.0.0],
               files: { ["CHANGELOG.md", LaterCommit::SHA] => CHANGELOG,
                        ["CHANGELOG.md", "trunk"] => CHANGELOG } }.freeze

  def test_goes_on_to_move_stable_when_it_lags_behind_the_highest_release
    @github = FakeGitHub.new(**RECORDED, stable: RELEASED)

    assert_equal [0, "commit=\nversion=\ntag=\nrecord-tag=v2.0.0\nrecord-commit=#{SHA}\npublished=false\n" \
                     "record=true\n"], [run_with(LaterCommit::TRUNK), outputs]
  end

  def test_says_that_it_moves_stable
    @github = FakeGitHub.new(**RECORDED, stable: RELEASED)
    run_with(LaterCommit::TRUNK)

    assert summary.end_with?("GitHub has published v2.0.0 of #{SHA}, and trunk's changelog records it, but stable " \
                             "doesn't point at it, so Cutter moves stable.\n")
  end

  def test_goes_on_to_nothing_when_stable_points_at_the_highest_release
    @github = FakeGitHub.new(**RECORDED, stable: SHA)
    run_with(LaterCommit::TRUNK)

    assert_equal "commit=\nversion=\ntag=\npublished=false\nrecord=false\n", outputs
  end
end
