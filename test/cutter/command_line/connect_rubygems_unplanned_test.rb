# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsUnplannedTest < RubyGemsConnectTestCase
  def test_says_to_come_back_after_the_first_release
    site.release({})

    assert_unplanned "no newest release of acme/invoice on GitHub has a gem; run this again after the first one " \
                     "that does"
  end

  def test_says_where_the_steps_for_a_private_repository_are
    [[{}, 404], [{ "full_name" => "acme/invoice", "private" => true }, 200]].each do |answer|
      site.on(ConnectedSite::REPOSITORY, *answer)

      assert_match(/GitHub has no public repository ACME.invoice, .*rubygems.md#trusted-publisher/, connect.end)
    end
  end

  def test_says_which_gems_there_are_for_one_that_isnt
    assert_unplanned "no release has a gem invocie; the newest have invoice", "invocie"
  end

  def test_stops_when_github_fails
    site.on(ConnectedSite::REPOSITORY, {}, 502)

    assert_unplanned "gh: Refused (HTTP 502)"
  end

  private

  def assert_unplanned(message, *words)
    # A command with no plan asks a person nothing, and changes nothing.
    keyboard = Keyboard.typing("ada", "pass word")

    assert_stopped message, connect(*words, input: keyboard)
    assert_equal [0, []], [keyboard.pos, site.posts]
  end
end
