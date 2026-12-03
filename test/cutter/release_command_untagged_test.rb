# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedTest < UntaggedTestCase
  def test_tags_the_commit_with_an_annotated_tag_of_the_version
    run_untagged

    assert_equal [FakeTags::Created.new("v0.4.0", SHA, :run)], github.created
  end

  def test_publishes_the_release_of_the_tag_with_the_runs_files
    status = run_untagged

    assert_equal [0, "v0.4.0", "Invoice 0.4.0"], [status, *github.published.map { [it.tag, it.title] }.first]
  end

  def test_tags_the_commit_before_it_publishes
    run_untagged

    assert_equal [FakeTags::Created, FakeGitHub::Published], github.requests.grep(Data).map(&:class)
  end

  def test_releases_a_projects_first_version
    held(tags: {}, releases: [])
    run_untagged({}, record: { tags: ["v0.1.0"] })

    assert_equal [["v0.1.0"], ["v0.1.0"]], [github.created.map(&:tag), github.published.map(&:tag)]
  end
end
