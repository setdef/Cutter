# frozen_string_literal: true

require "test_helper"
require "cutter/github/record_client"
require "support/canned_app"
require "support/client_test_case"

class GitHubRecordClientTest < ClientTestCase
  REF = "GET #{REPO}/git/ref/heads/stable".freeze
  UPDATE = "PATCH #{REPO}/git/refs/heads/stable".freeze

  def setup
    super
    stand_in.on(REF, { ref: "refs/heads/stable", object: { type: "commit", sha: "2" * 40 } })
    stand_in.on(UPDATE, { ref: "refs/heads/stable" })
  end

  def test_mints_the_apps_token_before_it_moves_a_branch
    CannedApp.answer(stand_in)

    assert_equal [CannedApp::INSTALLATION, CannedApp::TOKENS, REF, UPDATE], moved(&:branch_with_app).map(&:line)
  end

  def test_moves_a_branch_with_the_apps_token
    CannedApp.answer(stand_in)

    authorizations = moved(&:branch_with_app).last(2).map { it.headers["authorization"] }

    assert_equal ["Bearer #{CannedApp::TOKEN}"] * 2, authorizations
  end

  def test_mints_nothing_to_move_a_branch_with_the_runs_token
    assert_equal [REF, UPDATE], moved(&:branch).map(&:line)
  end

  private

  def moved
    recorder = Cutter::GitHub::RecordClient.new(connection, "acme/invoice", "7", app_token("1234", AppKey::PEM))
    yield(recorder, "stable").point("1" * 40)
    stand_in.requests
  end
end
