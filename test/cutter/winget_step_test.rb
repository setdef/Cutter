# frozen_string_literal: true

require "test_helper"
require "cutter/unproposed_releases"
require "support/winget_step_test_case"

class WinGetStepTest < WinGetStepTestCase
  def test_proposes_a_release_and_closes_its_issues
    assert_equal ["::notice::Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}\n", [],
                  ["winget releases", "winget v0.4.0"]], run_step.ended
  end

  def test_leaves_a_pre_release_out
    assert_equal ["::notice::Cutter doesn't propose the pre-release v2.0.0-beta.1 to WinGet.\n", []],
                 [run_step({ "" => "v2.0.0-beta.1" }).out, writes]
  end

  def test_says_nothing_of_a_package_that_isnt_on_winget
    assert_equal ["", []], [run_step({ "receipt/" => "receipt/v0.4.0" }).out, stand_in.requests]
  end

  def test_asks_for_the_setting_when_no_package_has_one
    assert_includes run_step(enrollment: Cutter::WinGet::Enrollment.read({})).told, Cutter::WinGet::Unlisted::UNSET
  end

  def test_names_the_input_that_it_cant_read
    assert_equal "winget releases", Cutter::UnproposedReleases.unread.key
  end
end
