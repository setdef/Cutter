# frozen_string_literal: true

require "test_helper"
require "cutter/github/carry_client"
require "support/client_test_case"

class GitHubCarryClientTest < ClientTestCase
  TIP = "a" * 40
  LINES = "GET #{REPO}/git/matching-refs/heads/invoice/release/?per_page=100".freeze
  HEAD = "b" * 40
  COMPARE = "GET #{REPO}/compare/#{TIP}...#{HEAD}?per_page=1".freeze

  def test_lists_the_tip_of_each_release_branch_of_a_prefix
    stand_in.on(LINES, [{ ref: "refs/heads/invoice/release/1.0", object: { sha: TIP } }])

    assert_equal({ "invoice/release/1.0" => TIP }, carrier.line_tips("invoice/"))
  end

  def test_tells_that_a_commit_has_history_the_tip_lacks
    stand_in.on(COMPARE, { status: "diverged" })

    assert carrier.lacks?(TIP, HEAD)
  end

  def test_tells_that_the_tip_holds_every_commit_of_a_commit
    stand_in.on(COMPARE, { status: "behind" })

    refute carrier.lacks?(TIP, HEAD)
  end

  def test_gives_the_time_github_published_a_tags_release
    stand_in.on("GET #{REPO}/releases/tags/invoice/v1.1.0", { published_at: "2026-11-02T09:30:00Z" })

    assert_equal Time.utc(2026, 11, 2, 9, 30), carrier.published_at("invoice/v1.1.0")
  end

  def test_gives_no_time_for_a_tag_with_no_published_release
    assert_nil carrier.published_at("v1.1.0")
  end

  def test_gives_the_apps_token_as_credentials_for_git
    app = app_token("", "")

    assert_same app, Cutter::GitHub::CarryClient.new(connection, "acme/invoice", "7", app).app_credentials
  end

  private

  def carrier = Cutter::GitHub::CarryClient.new(connection, "acme/invoice", "7", app_token("", ""))
end
