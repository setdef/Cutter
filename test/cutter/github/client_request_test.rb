# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientRequestTest < ClientTestCase
  def test_sends_the_token_and_the_api_version
    client.release?("v0.4.0")

    assert_equal ["Bearer secret-token", "application/vnd.github+json", "2022-11-28"],
                 request(0).headers.values_at("authorization", "accept", "x-github-api-version")
  end

  def test_says_what_it_requests_before_it_asks
    client.release?("v0.4.0")

    assert_equal "Cutter: GET #{stand_in.url}#{REPO}/releases/tags/v0.4.0\n", log.string
  end

  def test_raises_on_an_answer_it_did_not_expect
    stand_in.on("GET #{REPO}/git/ref/tags/v0.4.0", { message: "Resource not accessible" }, 403)

    assert_equal "GitHub answered 403 to GET #{stand_in.url}#{REPO}/git/ref/tags/v0.4.0: " \
                 '{"message":"Resource not accessible"}',
                 assert_raises(Cutter::GitHub::Error) { client.annotated_tag?("v0.4.0") }.message
  end

  def test_raises_on_a_release_lookup_it_did_not_expect
    stand_in.on("GET #{REPO}/releases/tags/v0.4.0", {}, 500)

    assert_raises(Cutter::GitHub::Error) { client.release?("v0.4.0") }
  end
end
