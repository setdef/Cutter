# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepUnproposedTest < WinGetStepTestCase
  def setup
    super
    microsoft.ready("0.2.0")
    listed = %w[v0.4.0 v0.3.0].map(&WinGetStepRun::LISTED)
    stand_in.on("GET /repos/acme/invoice/releases?per_page=100", listed)
  end

  def test_keeps_their_issues_when_the_release_cant_be_proposed
    released("v0.4.0", "invoice-x64.msi")

    assert_equal ["winget releases"], run_step.cleared
  end

  def test_closes_them_once_the_request_is_there_and_waits_for_a_person
    microsoft.requested("cutter/Acme.Invoice", "0.4.0", "Needs-CLA")

    assert_equal ["winget releases", "winget v0.3.0"], run_step.cleared
  end

  def test_keeps_them_at_a_pre_release
    assert_equal ["winget releases", "winget v1.0.0-beta.1"], run_step({ "" => "v1.0.0-beta.1" }).cleared
  end

  private

  def microsoft = WinGetAnswers.new(stand_in)
end
