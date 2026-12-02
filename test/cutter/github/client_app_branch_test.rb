# frozen_string_literal: true

require "test_helper"
require "support/canned_app"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientAppBranchTest < ClientTestCase
  SHA = NotBisectBranches::SHA
  CREATE = "POST #{REPO}/git/refs".freeze

  def test_creates_a_branch_with_the_apps_token
    CannedApp.answer(stand_in)
    stand_in.on(CREATE, { ref: "refs/heads/bisect/#{SHA}" }, 201)
    app_cop.create_branch_with_app("bisect/#{SHA}", SHA)
    *minting, created = stand_in.requests

    assert_equal [[CannedApp::INSTALLATION, CannedApp::TOKENS, CREATE], "Bearer #{CannedApp::TOKEN}",
                  { "ref" => "refs/heads/bisect/#{SHA}", "sha" => SHA }],
                 [[*minting, created].map(&:line), created.headers["authorization"], created.json]
  end

  def test_mints_nothing_to_create_a_branch_with_the_runs_token
    stand_in.on(CREATE, { ref: "refs/heads/bisect/#{SHA}" }, 201)
    app_cop.create_branch("bisect/#{SHA}", SHA)

    assert_equal [CREATE], stand_in.requests.map(&:line)
  end
end
