# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepTest < WinGetStepTestCase
  def test_proposes_a_release_and_closes_its_issues
    run_step("" => "v0.4.0")

    assert_equal ["::notice::Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}\n",
                  [[], ["winget releases", "winget v0.4.0"]]], [out.string, [desk.concerns, desk.cleared]]
  end

  def test_leaves_a_pre_release_out
    run_step("" => "v2.0.0-beta.1")

    assert_equal ["::notice::Cutter doesn't propose the pre-release v2.0.0-beta.1 to WinGet.\n", []],
                 [out.string, writes]
  end

  def test_says_nothing_of_a_package_that_isnt_on_winget
    run_step("receipt/" => "receipt/v0.4.0")

    assert_equal ["", []], [out.string, stand_in.requests]
  end

  def test_names_the_input_that_it_cant_read
    assert_equal "winget releases", Cutter::UnproposedReleases.unread.key
  end
end
