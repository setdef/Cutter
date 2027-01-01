# frozen_string_literal: true

require "test_helper"
require "support/release_command_tag_test_case"

class ReleaseCommandStableSaidTest < ReleaseCommandTagTestCase
  def test_says_nothing_of_stable_where_it_belongs
    nothing_to_release(releases: ["v1.0.0"], stable: PREPARED)

    assert_equal [[], "Nothing to release.\n"], [github.moved, summary]
  end

  def test_closes_the_issue_about_stable_where_it_belongs
    open_issue
    nothing_to_release(releases: ["v1.0.0"], stable: PREPARED)

    assert_equal [3], tracker.changes.grep(FakeTracker::Closed).map(&:number)
  end

  def test_succeeds_and_warns_when_github_fails_to_list_the_tags
    first(releases: ["v1.0.0"])
    def github.tags = raise(Cutter::GitHub::Error.answered("GET /repos/acme/invoice/tags", 502))

    assert_equal 0, release({}, note: nil)
    assert_includes summary, "a later run of the release job looks at stable again"
  end

  def test_succeeds_and_files_an_issue_when_github_refuses_the_move_and_there_is_no_app
    first(releases: ["v1.0.0"], differing: true)

    assert_equal 0, release({}, note: nil)
    assert_equal ["Cutter can't move `stable`"], tracker.changes.grep(FakeTracker::Filed).map(&:title)
  end

  private

  def nothing_to_release(**state)
    first(**state)
    release({}, note: nil)
  end

  def open_issue
    body = "#{Cutter::Issues::Marker.new('release stable').line}\n"
    scene.tracker = FakeTracker.new([FakeTracker.issue(3, body)])
  end
end
