# frozen_string_literal: true

require "test_helper"
require "support/download_test_case"

class GitHubDownloadTest < DownloadTestCase
  def test_gives_the_bytes_github_sends
    stand_in.raw("GET #{ASSET}", "gem bytes")

    assert_equal "gem bytes", bytes
  end

  def test_asks_github_for_the_bytes_with_the_token
    stand_in.raw("GET #{ASSET}", "gem bytes")
    bytes

    assert_equal ["Bearer secret-token", "application/octet-stream"],
                 request(0).headers.values_at("authorization", "accept")
  end

  def test_fails_when_github_refuses_the_bytes
    assert_equal "GitHub answered 404 to GET #{ASSET}", refusal
  end
end
