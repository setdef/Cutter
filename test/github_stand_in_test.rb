# frozen_string_literal: true

require "test_helper"
require "timeout"
require "support/github_stand_in"

class GitHubStandInTest < Minitest::Test
  def test_stops_when_nothing_has_asked_it_anything
    assert_nil Timeout.timeout(10) { GitHubStandIn.open { nil } }
  end
end
