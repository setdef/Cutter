# frozen_string_literal: true

require "test_helper"
require "cutter/github/record_client"
require "support/client_test_case"

class GitHubRecordClientCreateTagTest < ClientTestCase
  TAGS = "POST #{REPO}/git/tags".freeze
  REFS = "POST #{REPO}/git/refs".freeze

  def setup
    super
    stand_in.on(TAGS, { sha: "5" * 40 }, 201)
    stand_in.on(REFS, { ref: "refs/tags/v0.4.0" }, 201)
  end

  def test_creates_an_annotated_tag_object_of_the_commit_and_then_its_ref
    assert_equal [TAGS, REFS], created.map(&:line)
  end

  def test_points_the_ref_at_the_tag_object
    assert_equal({ "ref" => "refs/tags/v0.4.0", "sha" => "5" * 40 }, created.last.json)
  end

  def test_fails_when_github_refuses_the_ref
    stand_in.on(REFS, { message: "Resource not accessible by integration" }, 403)

    refused = assert_raises(Cutter::GitHub::Error) { created }

    assert_equal [403, "GitHub answered 403 to #{REFS}"], [refused.status, refused.message]
  end

  private

  def created
    Cutter::GitHub::RecordClient.new(connection, "acme/invoice", "7", app_token("", "")).create_tag("v0.4.0", "4" * 40)
    stand_in.requests
  end
end
