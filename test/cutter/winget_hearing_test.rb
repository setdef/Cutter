# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingTest < WinGetHearingTestCase
  LATE = "::warning::GitHub answered 502 to GET #{MicrosoftAnswers::OWN}/releases?per_page=100; " \
         "#{Cutter::WinGet::Unheard::LATER}\n".freeze

  def test_closes_the_issue_once_microsoft_has_merged_the_request
    microsoft.asked(MicrosoftAnswers::MERGED)
    hear

    assert_cleared "winget v0.4.0"
  end

  def test_says_nothing_while_microsoft_reviews
    microsoft.asked(MicrosoftAnswers.labeled("Azure-Pipeline-Passed"))
    hear

    assert_cleared
  end

  def test_tells_a_person_what_microsoft_waits_for
    microsoft.asked(MicrosoftAnswers.labeled("Needs-CLA"))
    hear

    assert_equal ["Cutter can't publish `v0.4.0` to WinGet"], desk.concerns.map(&:title)
    assert_told "Microsoft waits for you in #{ADDRESS}, with the label Needs-CLA"
  end

  def test_asks_nothing_when_the_project_has_released_nothing
    microsoft.list({})
    hear

    assert_cleared
  end

  def test_warns_and_goes_on_when_github_fails
    stand_in.on("GET #{MicrosoftAnswers::OWN}/releases?per_page=100", {}, 502)

    assert_equal [0, LATE], [hear, warned]
  end
end
