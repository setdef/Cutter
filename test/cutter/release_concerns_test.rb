# frozen_string_literal: true

require "test_helper"
require "cutter/release_concerns"

class ReleaseConcernsTest < Minitest::Test
  def test_shows_a_tags_name_as_code_in_the_title_so_that_it_mentions_nobody_and_links_nothing
    concern = Cutter::ReleaseConcerns.release("v1-@kerrick-#12", "a check stopped the run")

    assert_equal "Cutter can't finish the release of `v1-@kerrick-#12`", concern.title
  end

  def test_says_how_a_job_leaves_its_work_out_without_being_skipped
    assert_unpassed_says "put the `if:` on the job's steps instead"
    assert_unpassed_says "docs/how-to/leave-out-work.md#skip-the-steps-not-the-job"
  end

  def test_says_that_the_changes_wait_for_a_run_in_which_every_job_passes
    assert_unpassed_says "the changes wait for a run in which every job passes"
  end

  private

  def assert_unpassed_says(text)
    concern = Cutter::ReleaseConcerns.unpassed("main", "docs did not pass in this run")

    assert_includes concern.body("the run"), text
  end
end
