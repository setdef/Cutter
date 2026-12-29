# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"
require "cutter/release_concerns"

class ReleaseConcernsTest < Minitest::Test
  STUCK = %w[v1.0.0 v0.4.0 v1.0.1 v2.0.0 v1.0.0-beta.1 v1-@kerrick-#12].to_h do |name|
    [name, Cutter::ReleaseConcerns.release(Cutter::Tag.new(name), "a check stopped the run")]
  end.freeze

  def test_shows_a_tags_name_as_code_in_the_title_so_that_it_mentions_nobody_and_links_nothing
    assert_equal "Cutter can't finish the release of `v1-@kerrick-#12`", STUCK.fetch("v1-@kerrick-#12").title
  end

  def test_says_what_waits_for_a_1_0_0_that_is_stuck_and_what_settles_it
    body = STUCK.fetch("v1.0.0").body("the run")

    assert_includes body, "While the tag's commit is on `trunk`, Cutter releases nothing else from there until 1.0.0 " \
                          "is out, or until you delete the tag and revert the commit."
    assert_includes body, "docs/how-to/release-1.0.md#if-100-doesnt-come-out"
  end

  def test_says_that_only_its_package_waits_for_a_1_0_0_of_a_package
    tag = Cutter::PackageTag.new("invoice/v1.0.0", "invoice/")

    assert_includes Cutter::ReleaseConcerns.release(tag, "a check stopped the run").body("the run"),
                    "Cutter releases nothing else of that package from there until 1.0.0 is out"
  end

  def test_says_of_no_other_version_that_the_rest_waits_for_it
    bodies = STUCK.except("v1.0.0").values.map { it.body("the run") }

    assert_empty(bodies.grep(/nothing else|release-1\.0\.md/))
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
