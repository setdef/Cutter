# frozen_string_literal: true

require "test_helper"
require "support/canned_release"
require "support/stale_draft_run"

class ReleaseDraftTest < Minitest::Test
  REPO = CannedRelease::REPO

  def test_succeeds_over_a_draft_an_earlier_run_left
    assert_equal 0, StaleDraftRun.run.status
  end

  def test_deletes_the_draft_before_it_creates_its_own
    assert_equal ["DELETE #{REPO}/releases/7", "POST #{REPO}/releases"], StaleDraftRun.run.publishing.first(2)
  end

  def test_says_on_standard_error_that_it_deleted_the_draft_and_its_id
    assert_includes StaleDraftRun.run.err, "Cutter: deleted the draft release 7 of v0.4.0, which an earlier run left\n"
  end
end
