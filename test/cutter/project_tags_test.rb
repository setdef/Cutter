# frozen_string_literal: true

require "test_helper"
require "cutter/project"
require "cutter/project_tags"
require "cutter/version"
require "support/fake_github"

class ProjectTagsTest < Minitest::Test
  TAGS = { "v1.0.0" => "1" * 40, "v1.1.0" => "2" * 40, "v1.0.1" => "3" * 40, "v2.0.0" => "4" * 40,
           "notes" => "5" * 40 }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(tags: TAGS)
  end

  def test_gives_the_tags_above_a_version_the_highest_first
    assert_equal %w[v2.0.0 v1.1.0], above("1.0.1")
  end

  def test_gives_no_tag_above_the_highest
    assert_empty above("2.0.0")
  end

  def test_finds_a_published_release_above_a_version
    @github = FakeGitHub.new(tags: TAGS, releases: %w[v1.1.0])

    assert released_above?("1.0.1")
    refute released_above?("1.1.0")
  end

  def test_asks_for_the_tags_once
    tags = Cutter::ProjectTags.new(@github, Cutter::Project.new("CHANGELOG.md"))
    tags.above(Cutter::Version.parse("1.0.0"))
    tags.highest_first

    assert_equal [:tags], @github.requests
  end

  private

  def tags = Cutter::ProjectTags.new(@github, Cutter::Project.new("CHANGELOG.md"))

  def above(version) = tags.above(Cutter::Version.parse(version)).map { it.tag.to_s }

  def released_above?(version) = tags.released_above?(Cutter::Version.parse(version))
end
