# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "cutter/project"
require "cutter/project_tags"
require "cutter/tag_form"
require "cutter/undeclared_files"
require "cutter/version"
require "support/fake_github"

class ProjectPrereleaseTagsTest < Minitest::Test
  # How a project would name tags whose versions may have a prerelease part.
  PRERELEASED = Cutter::PrereleaseForm.new

  def initialize(name)
    super
    @package = Cutter::Package.new("invoice/", "CHANGELOG.md", Cutter::ProjectFiles.new, PRERELEASED)
  end

  def test_orders_a_projects_tags_by_precedence
    tags = { "v4.1.0-beta.2" => "1" * 40, "v4.1.0" => "2" * 40, "v4.1.0-beta.10" => "3" * 40, "v4.0.10" => "4" * 40 }
    project = Cutter::Project.new("CHANGELOG.md", Cutter::ProjectFiles.new, PRERELEASED)
    sorted = Cutter::ProjectTags.new(FakeGitHub.new(tags:), project).highest_first

    assert_equal(%w[v4.1.0 v4.1.0-beta.10 v4.1.0-beta.2 v4.0.10], sorted.map { it.tag.to_s })
  end

  def test_makes_a_packages_tag_of_a_version_with_a_prerelease_part
    assert_equal "invoice/v1.2.0-beta.1", @package.tag_of(Cutter::Version.parse("1.2.0-beta.1")).to_s
  end

  def test_reads_a_packages_tag_of_a_version_with_a_prerelease_part
    assert_equal "1.2.0-beta.1", @package.tag("invoice/v1.2.0-beta.1").version.to_s
  end

  def test_leaves_out_a_tag_with_a_prerelease_part_for_a_project_whose_changelog_calls_for_its_versions
    tags = { "v1.2.0-alpha.1" => "1" * 40, "v1.1.0" => "2" * 40 }
    sorted = Cutter::ProjectTags.new(FakeGitHub.new(tags:), Cutter::Project.new("CHANGELOG.md")).highest_first

    assert_equal(%w[v1.1.0], sorted.map { it.tag.to_s })
  end
end
