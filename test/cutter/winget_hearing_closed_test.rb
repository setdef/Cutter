# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingClosedTest < WinGetHearingTestCase
  UNANSWERED = Cutter::WinGet::Fate::UNANSWERED
  REFUSED = "Microsoft closed #{ADDRESS} without taking 0.4.0".freeze

  def setup
    super
    WinGetAnswers.new(stand_in).published
  end

  def test_opens_a_request_again_that_microsoft_closed_for_want_of_activity
    microsoft.asked(MicrosoftAnswers.closed(10, UNANSWERED))
    hear

    assert_equal [RERUN], reruns
  end

  def test_tells_a_person_when_microsoft_did_so_twice
    microsoft.asked(MicrosoftAnswers.closed(2, UNANSWERED), MicrosoftAnswers.closed(20, UNANSWERED))
    hear

    assert_told REFUSED
  end

  def test_tells_a_person_when_microsoft_refuses_the_app
    microsoft.asked(MicrosoftAnswers.closed(10))
    hear

    assert_told REFUSED
  end

  def test_closes_the_issue_when_winget_has_the_version_from_somebody_else
    WinGetAnswers.new(stand_in).published("0.4.0")
    microsoft.asked(MicrosoftAnswers.closed(10))
    hear

    assert_cleared "winget v0.4.0"
  end
end
