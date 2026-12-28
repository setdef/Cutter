# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubAllowanceTest < ClientTestCase
  TAGS = "GET #{REPO}/tags".freeze

  def test_covers_anything_until_github_says_what_is_left
    assert client.allowance.covers?(1000)
  end

  def test_covers_what_github_says_is_left
    answer({ "X-RateLimit-Remaining" => "41", "X-RateLimit-Resource" => "core" })

    assert_equal [true, false], covered(41, 42)
  end

  def test_covers_less_once_some_of_it_is_kept
    answer({ "X-RateLimit-Remaining" => "41" })
    client.allowance.keep(10)

    assert_equal [true, false], covered(31, 32)
  end

  def test_covers_nothing_once_github_refused_a_request_for_a_limit
    answer({ "X-RateLimit-Remaining" => "41" })
    answer({ "Retry-After" => "60" }, 403)

    assert_equal [false], covered(1)
  end

  def test_leaves_out_requests_that_github_counts_apart
    answer({ "X-RateLimit-Remaining" => "41" })
    answer({ "X-RateLimit-Remaining" => "2", "X-RateLimit-Resource" => "search" })

    assert_equal [true], covered(41)
  end

  private

  def answer(headers, status = 200)
    stand_in.limit(TAGS, status, headers)
    connection.request("GET", "#{REPO}/tags")
  end

  def covered(*requests) = requests.map { client.allowance.covers?(it) }
end
