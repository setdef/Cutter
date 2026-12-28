# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "support/prepare_test_case"

class PrepareCommandFetchTest < PrepareTestCase
  DENIED = "fatal: unable to access 'https://github.com/acme/invoice.git/': The requested URL returned error: 403\n"

  def test_leaves_the_release_to_a_later_run_when_the_fetch_fails
    unfetched("")

    assert_equal 0, prepare
    assert_left_alone("git fetch failed; a later run for trunk releases what this one left")
    assert_empty tracker.changes
  end

  def test_files_an_issue_when_github_refuses_the_fetch
    unfetched(DENIED)

    assert_equal 0, prepare
    assert_left_alone("GitHub answered 403 to the fetch of trunk; no run for trunk gets past this until you put the " \
                      "cause right")
    assert_equal ["Cutter can't release from `trunk`"], tracker.changes.map(&:title)
  end

  def test_warns_and_succeeds_when_it_cant_file_that_issue_either
    # A red run would have the build cop revert a commit for it.
    scene.tracker = FakeTracker.new(failing: { file: Cutter::GitHub::Error.answered("POST /issues", 403) })
    unfetched(DENIED)

    assert_equal 0, prepare
  end

  private

  def unfetched(said)
    checkout.define_singleton_method(:fetch) { raise Cutter::GitFailure.new("git fetch failed", stderr: said) }
  end
end
