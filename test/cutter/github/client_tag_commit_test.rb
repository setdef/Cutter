# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientTagCommitTest < ClientTestCase
  TAG_OBJECT = "a" * 40
  OTHER_TAG_OBJECT = "b" * 40
  COMMIT = "c" * 40

  def test_finds_the_commit_an_annotated_tag_points_at
    canned.tag("tag")
    canned.tag_target("commit", COMMIT)

    assert_equal COMMIT, client.tag_commit("v0.4.0")
  end

  def test_finds_the_commit_of_a_tag_of_a_tag
    canned.tag("tag")
    canned.tag_target("tag", OTHER_TAG_OBJECT)
    stand_in.on("GET #{REPO}/git/tags/#{OTHER_TAG_OBJECT}", { object: { type: "commit", sha: COMMIT } })

    assert_equal COMMIT, client.tag_commit("v0.4.0")
  end

  def test_finds_the_commit_a_lightweight_tag_points_at
    canned.tag("commit")

    assert_equal TAG_OBJECT, client.tag_commit("v0.4.0")
  end
end
