# frozen_string_literal: true

require "test_helper"
require "support/winget_hearing_test_case"

class WinGetHearingTakenTest < WinGetHearingTestCase
  def setup
    super
    microsoft.list("v0.5.0" => 2, "v0.4.0" => 48)
  end

  def test_closes_the_issue_of_a_release_whose_place_a_newer_one_took_in_the_request
    microsoft.asked({}, version: "0.5.0")
    hear

    assert_cleared "winget v0.4.0"
  end

  def test_closes_the_issues_of_the_releases_that_winget_has_or_has_passed
    WinGetAnswers.new(stand_in).published("0.5.0")
    hear

    assert_cleared "winget v0.5.0", "winget v0.4.0"
  end

  def test_keeps_the_issue_of_a_request_that_no_newer_release_went_into
    # v0.5.0's job couldn't propose it, so the request still adds 0.4.0 and
    # waits for a person to agree to Microsoft's terms.
    microsoft.asked(MicrosoftAnswers.labeled("Needs-CLA"))
    hear

    assert_equal [["Cutter can't publish `v0.4.0` to WinGet"], []], [desk.concerns.map(&:title), desk.cleared]
  end
end
