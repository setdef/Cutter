# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingReleasesTest < WinGetHearingTestCase
  def test_leaves_a_release_that_nobody_proposed_to_its_job
    microsoft.asked
    hear

    assert_cleared
  end

  def test_leaves_a_release_to_its_job_when_the_last_request_adds_the_one_before
    microsoft.asked({})
    microsoft.adds("0.3.0")
    hear

    assert_cleared
  end

  def test_closes_the_issue_of_a_release_whose_place_a_newer_one_took
    microsoft.list("v0.5.0" => 2, "v0.4.0" => 48)
    microsoft.asked
    hear

    assert_cleared "winget v0.4.0"
  end

  def test_asks_for_the_request_of_a_patch_of_an_older_line
    microsoft.list("v1.1.0" => 1000, "v1.0.1" => 2)
    microsoft.asked(MicrosoftAnswers::MERGED, branch: "#{MicrosoftAnswers::MAIN}-1.0.1")
    microsoft.adds("1.0.1")
    hear

    assert_cleared "winget v1.0.1"
  end

  def test_asks_nothing_about_a_release_of_more_than_30_days_ago
    microsoft.list("v0.4.0" => 31 * 24)
    hear

    assert_empty stand_in.requests.map(&:line).grep(/microsoft/)
  end
end
