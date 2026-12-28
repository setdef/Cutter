# frozen_string_literal: true

require "test_helper"
require "support/patch_record_test_case"

class RecordStepStableTest < PatchRecordTestCase
  MOVED = FakeStable::Moved.new("stable", PatchRepository::TAGGED, nil, :run)

  def test_moves_stable_after_it_records_on_every_branch
    record

    assert_equal [FakeGitHub::Started.new("ci.yml", BRANCH), FakeGitHub::Started.new("ci.yml", "trunk"), MOVED],
                 github.requests.grep(FakeGitHub::Started).push(*github.moved)
  end

  def test_says_it_moved_stable_last
    record

    assert_equal "Created stable at 4f2a9c1, the commit of v1.0.1.", summary.lines(chomp: true).last
  end

  def test_moves_no_stable_when_a_record_stops
    @command = FakeCommand.new { "the record-command exited with 3" }

    assert_equal [0, []], [record, github.moved]
  end

  def test_moves_stable_when_every_branch_records_the_release_already
    on_branch({ "CHANGELOG.md" => "## [Unreleased]\n\n## [1.0.1] - 2026-11-27\n" })
    @trunk = FakeCheckout.new({ "CHANGELOG.md" => "## [Unreleased]\n\n## [1.0.1] - 2026-11-27\n" })

    assert_equal [0, [], [MOVED]], [record, pushed, github.moved]
  end

  def test_moves_no_stable_for_a_patch_below_a_higher_release
    tags = { **PatchRepository::HELD.fetch(:tags), "v1.1.0" => "b" * 40 }
    @github = FakeGitHub.new(**PatchRepository::HELD, tags:, releases: %w[v1.0.0 v1.1.0])

    assert_equal [0, []], [record, github.moved]
  end

  def test_succeeds_when_the_move_needs_an_app_that_has_a_problem
    @github = FakeGitHub.new(**PatchRepository::HELD, differing: true, app: "the app-id input is set, but the record " \
                                                                            "step got no app-private-key secret")

    assert_equal 0, record
  end
end
