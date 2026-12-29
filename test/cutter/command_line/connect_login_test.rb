# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectLoginTest < RubyGemsConnectTestCase
  def test_reads_github_through_gh_with_its_login_and_gives_rubygems_nothing_of_it
    connect

    assert_equal [[FakeGh::LOGIN]] * 2, [credentials("/repos/"), credentials("/assets/")]
    refute_includes credentials("/api/"), FakeGh::LOGIN
  end

  private

  def credentials(path) = GitHubStandIn::Request.credentials(site.requests, path)
end
