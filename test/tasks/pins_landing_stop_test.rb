# frozen_string_literal: true

require "test_helper"
require "support/pins_landing_test_case"

class PinsLandingStopTest < PinsLandingTestCase
  def test_fails_when_trunk_moves_under_every_try
    assert_equal [1, []], [land(pin, Answered.new(checkout, LOST)), dispatches.started]
    assert_match(/\A::error::.*trunk moved under every try/, out.string)
  end

  def test_fails_when_github_refuses_the_push
    refusal = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"

    assert_equal [1, []], [land(pin, Answered.new(checkout, refusal)), dispatches.started]
    assert_match(/\A::error::GitHub refused the push to trunk: /, out.string)
  end

  def test_fails_when_git_cannot_fetch_trunk
    unfetched = checkout_of(File.join(File.dirname(trunk.url), "nowhere.git"))

    assert_equal [1, []], [land(pin, unfetched), dispatches.started]
    assert_match(/\A::error::git fetch failed/, out.string)
  end
end
