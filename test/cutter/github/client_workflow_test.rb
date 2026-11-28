# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientWorkflowTest < ClientTestCase
  DISPATCH = "POST #{REPO}/actions/workflows/ci.yml/dispatches".freeze

  def test_starts_the_workflow
    stand_in.on(DISPATCH, {}, 204)
    client.start_workflow("ci.yml", "trunk")

    assert_equal DISPATCH, request(0).line
  end

  def test_starts_it_on_the_branch
    stand_in.on(DISPATCH, {}, 204)
    client.start_workflow("ci.yml", "trunk")

    assert_equal({ "ref" => "trunk" }, request(0).json)
  end

  def test_names_a_workflow_file_with_any_characters_as_one_part_of_the_path
    stand_in.on("POST #{REPO}/actions/workflows/c%20i%2F.yml/dispatches", {}, 204)
    client.start_workflow("c i/.yml", "trunk")

    assert_equal "POST #{REPO}/actions/workflows/c%20i%2F.yml/dispatches", request(0).line
  end

  def test_raises_when_github_refuses
    stand_in.on(DISPATCH, { message: "Workflow does not have 'workflow_dispatch' trigger" }, 422)

    error = assert_raises(Cutter::GitHub::Error) { client.start_workflow("ci.yml", "trunk") }
    assert_equal "GitHub answered 422 to #{DISPATCH}", error.message
  end
end
