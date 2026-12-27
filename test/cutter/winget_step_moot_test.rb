# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepMootTest < WinGetStepTestCase
  LIST = "GET /repos/acme/invoice/releases?per_page=100"

  def setup
    super
    WinGetAnswers.new(stand_in).ready("0.2.0")
  end

  def test_closes_the_issues_of_the_releases_before_but_that_of_an_older_lines_patch
    stand_in.on(LIST, %w[v0.4.0 v0.3.1 v0.3.0].map(&WinGetStepRun::LISTED))

    assert_equal ["winget releases", "winget v0.4.0", "winget v0.3.0"], run_step.cleared
  end

  def test_leaves_them_to_the_next_release_when_github_fails
    stand_in.on(LIST, {}, 502)

    assert_equal [0, ["winget releases", "winget v0.4.0"]], run_step.to_h.values_at(:status, :cleared)
  end
end
