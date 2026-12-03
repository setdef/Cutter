# frozen_string_literal: true

require "test_helper"
require "cutter/github/record_client"
require "support/client_test_case"

class GitHubRecordClientTagObjectTest < ClientTestCase
  TAGGER = ["github-actions[bot]", "41898282+github-actions[bot]@users.noreply.github.com"].freeze

  def setup
    super
    stand_in.on("POST #{REPO}/git/tags", { sha: "5" * 40 }, 201)
    stand_in.on("POST #{REPO}/git/refs", { ref: "refs/tags/v0.4.0" }, 201)
  end

  def test_names_the_tag_object_and_its_commit_and_gives_it_its_name_as_its_message
    assert_equal({ "tag" => "v0.4.0", "message" => "v0.4.0", "object" => "4" * 40, "type" => "commit" },
                 object.except("tagger"))
  end

  def test_tags_as_github_actions
    assert_equal TAGGER, object.fetch("tagger").values_at("name", "email")
  end

  def test_dates_the_tag_in_utc
    assert_match(/\A\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ\z/, object.fetch("tagger").fetch("date"))
  end

  private

  def object
    Cutter::GitHub::RecordClient.new(connection, "acme/invoice", "7", app_token("", "")).create_tag("v0.4.0", "4" * 40)
    stand_in.requests.first.json
  end
end
