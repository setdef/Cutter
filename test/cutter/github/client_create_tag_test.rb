# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientCreateTagTest < ClientTestCase
  COMMIT = "4" * 40
  OBJECT = "5" * 40
  TAGS = "POST #{REPO}/git/tags".freeze
  REFS = "POST #{REPO}/git/refs".freeze

  def test_creates_an_annotated_tag_object_of_the_commit_and_then_its_ref
    answers

    assert_equal [TAGS, REFS], created.map(&:line)
  end

  def test_gives_the_tag_object_its_name_message_and_commit_from_github_actions
    answers
    sent = created.first.json

    assert_equal({ "tag" => "v0.4.0", "message" => "v0.4.0", "object" => COMMIT, "type" => "commit" },
                 sent.except("tagger"))
    assert_equal ["github-actions[bot]", "41898282+github-actions[bot]@users.noreply.github.com"],
                 sent.fetch("tagger").values_at("name", "email")
  end

  def test_dates_the_tag_object_in_utc
    answers

    assert_match(/\A\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ\z/, created.first.json.fetch("tagger").fetch("date"))
  end

  def test_points_the_tags_ref_at_the_tag_object
    answers

    assert_equal({ "ref" => "refs/tags/v0.4.0", "sha" => OBJECT }, created.last.json)
  end

  def test_fails_when_github_refuses_the_ref
    stand_in.on(TAGS, { sha: OBJECT }, 201)
    stand_in.on(REFS, { message: "Resource not accessible by integration" }, 403)

    assert_equal "GitHub answered 403 to #{REFS}", assert_raises(Cutter::GitHub::Error) { created }.message
  end

  private

  def answers
    stand_in.on(TAGS, { sha: OBJECT }, 201)
    stand_in.on(REFS, { ref: "refs/tags/v0.4.0" }, 201)
  end

  def created
    client.create_tag("v0.4.0", COMMIT, "v0.4.0")
    stand_in.requests
  end
end
