# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepLateTest < NpmTestCase
  def test_holds_the_main_package_back_and_says_which_npm_hasnt_shown
    npm_with(late: { MAC => Float::INFINITY })
    publish

    assert_equal ["npm took #{MAC} 0.4.0, and hasn't shown it after 60 minutes",
                  "Cutter held back #{MAIN} 0.4.0, since npm doesn't have #{MAC}, which it needs"], warnings
    assert_includes desk.concerns.first.body("Run 7"), "run the `npm` job of the run named below again. That " \
                                                       "finishes the release."
  end

  def test_waits_for_nothing_that_no_package_left_to_publish_needs
    npm_with(refusals: { MAC => "npm publish failed: 403" }, late: { LINUX => Float::INFINITY })
    looked = events - ["look #{MAC}"]

    assert_equal [["publish #{LINUX}", "publish #{MAC}"], ""], [looked, log.string]
  end

  def test_keeps_waiting_after_a_look_that_failed
    npm_with(failing: { MAC => Cutter::Npm::Refusal.new("npm answered 503") })

    assert_equal "publish #{MAIN}", events.last
    assert_empty warnings
  end

  def test_publishes_the_other_packages_when_a_request_for_one_fails
    npm_with(failing: { LINUX => Cutter::GitHub::Error.new("npm was not reached") },
             refusals: { LINUX => "npm publish failed: timeout" })
    publish

    held = "Cutter held back #{MAIN} 0.4.0, since npm doesn't have #{LINUX}, which it needs"

    assert_equal ["#{LINUX} 0.4.0 latest", "#{MAC} 0.4.0 latest"], npm.published
    assert_equal ["npm was not reached", held], warnings
  end

  private

  def events
    publish
    npm.events
  end
end
