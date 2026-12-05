# frozen_string_literal: true

require "test_helper"
require "support/pins_landing_test_case"

class PinsLandingUnpushedTest < PinsLandingTestCase
  ADVICE = "; the next release's job raises the pins"

  def test_warns_and_succeeds_when_trunk_moves_under_every_try
    assert_unpushed(Answered.new(checkout, LOST), "trunk moved under every try to raise the pins")
  end

  def test_warns_and_succeeds_when_github_refuses_the_push
    refusal = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"

    assert_unpushed(Answered.new(checkout, refusal),
                    "GitHub refused the push to trunk: [remote rejected] (protected branch hook declined)")
  end

  def test_warns_and_succeeds_when_git_fails_to_push
    assert_unpushed(Answered.new(checkout, "error: failed to push some refs\n"), "git push failed")
  end

  def test_warns_and_succeeds_when_git_cannot_fetch_trunk
    unfetched = checkout_of(File.join(File.dirname(trunk.url), "nowhere.git"))

    assert_unpushed(unfetched, "git fetch failed")
  end

  def test_fails_with_its_backtrace_on_any_other_error
    broken = Class.new(SimpleDelegator) { def push = raise(ArgumentError, "a bug") }.new(checkout)

    assert_raises(ArgumentError) { land(pin, broken) }
  end

  private

  def assert_unpushed(landing_checkout, reason)
    # The job succeeds, starts no workflow, and says in a warning and in the
    # summary what happened and that the next release's job raises the pins.
    assert_equal [0, []], [land(pin, landing_checkout), dispatches.started]
    assert_equal ["::warning::#{reason}#{ADVICE}\n", "#{reason}#{ADVICE}\n"], [out.string, summary]
  end
end
