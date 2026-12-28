# frozen_string_literal: true

require "test_helper"
require "cutter/history"
require "support/fake_github"

class OwnTagsTest < Minitest::Test
  # WRITTEN is a version commit on TIP, and LATER one on the commit after it.
  EARLIER = "1a0b0c0#{'0' * 33}".freeze
  TIP = "3c0d0e0#{'0' * 33}".freeze
  NEXT = "4d0e0f0#{'0' * 33}".freeze
  WRITTEN = "5e0f0a0#{'0' * 33}".freeze
  LATER = "6f0a0b0#{'0' * 33}".freeze

  def initialize(name)
    super
    project = Cutter::Project.new("CHANGELOG.md")
    tags = { "v1.0.0" => EARLIER, "v1.0.1" => WRITTEN, "v1.0.2" => LATER, "v1.0.3" => NEXT }
    @github = FakeGitHub.new(trunk: [EARLIER, TIP, NEXT], tags:, beside: { WRITTEN => TIP, LATER => NEXT })
    @history = Cutter::History.new(@github, TIP, Cutter::ProjectTags.new(@github, project))
  end

  def test_counts_the_tag_of_a_version_commit_on_the_commit_as_the_commits
    assert_equal(["v1.0.1"], @history.on_commit.map { it.tag.to_s })
  end

  def test_takes_the_tag_of_a_version_commit_on_the_commit_for_none_after_it
    assert_equal "v1.0.3", @history.later.tag.to_s
  end

  def test_places_each_tag_with_one_request
    @history.latest
    @history.on_commit

    assert_equal 4, @github.requests.count(:place)
  end
end
