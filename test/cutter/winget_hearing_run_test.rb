# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingRunTest < WinGetHearingTestCase
  GONE = "GitHub has no run of v0.4.0 any more that has a winget job"

  def setup
    super
    microsoft.failed(46)
  end

  def test_takes_the_run_of_a_tag_that_a_person_pushed
    hear_of_a_persons_tag_on("Release v0.4.0\n")

    assert_equal [RERUN], reruns
  end

  def test_takes_the_run_of_a_persons_tag_on_a_commit_that_cutter_released_under_another
    hear_of_a_persons_tag_on(ReleaseRunAnswers.made("v0.3.0"))

    assert_equal [RERUN], reruns
  end

  def test_leaves_to_a_person_a_release_whose_run_github_no_longer_has
    stand_in.on("GET #{MicrosoftAnswers::OWN}/actions/runs/7", {}, 404)
    hear

    assert_told GONE
  end

  private

  def hear_of_a_persons_tag_on(message)
    answers = microsoft.release_run
    answers.committed(message)
    answers.pushed([ReleaseRunAnswers.run])
    hear
  end
end
