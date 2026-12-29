# frozen_string_literal: true

require "test_helper"
require "support/pypi_connect_test_case"

class PyPIAccountLoginTest < PyPIConnectTestCase
  def test_reads_github_through_gh_with_its_login
    connect

    assert_equal [FakeGh::LOGIN], GitHubStandIn::Request.credentials(requests, "/repos/")
  end
end
