# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"

class LeftForADayTest < LeftBehindTestCase
  WAITS = Cutter::BuildCop::RedJob.new("test", :stranded)
  OLD = BuildCopClock::NOW - (25 * 3600)

  def test_takes_it_back_after_a_day_and_tells_a_person
    late_run

    assert_taken_back
    assert_predicate decision, :stops?
  end

  def test_finishes_the_release_of_a_tag_that_is_there
    # GitHub failed between the tag and the release.
    behind(GREEN, ran("failure", attempt: 2), jobs: { 2 => [WAITS] }, tags: { "v0.4.0" => MADE.sha })

    assert_equal %w[rerun 2], [decision.action, decision.run]
  end

  def test_tells_a_person_about_a_tag_whose_run_failed_for_a_day
    late_run(tags: { "v0.4.0" => MADE.sha })

    assert_equal ["report", true], [decision.action, decision.stops?]
    assert_includes decision.summary, "has a tag, and the run that made it, #{PAGE}/2, didn't finish the release"
  end

  def test_leaves_a_run_alone_whose_later_job_failed_twice
    # The release is out, and the job is the project's.
    behind(GREEN, ran("failure", attempt: 2), tags: { "v0.4.0" => MADE.sha })

    assert_equal "none", decision.action
  end

  private

  def late_run(**)
    late = Cutter::BuildCop::CIRun.new(id: 2, commit: BROKE.sha, url: "#{PAGE}/2", created: OLD,
                                       attempt: Cutter::BuildCop::Attempt.new(2, "failure"))
    behind(GREEN, late, jobs: { 2 => [WAITS] }, **)
  end
end
