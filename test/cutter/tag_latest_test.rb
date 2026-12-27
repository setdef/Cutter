# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "cutter/project"
require "cutter/project_tags"
require "support/fake_github"

class TagLatestTest < Minitest::Test
  COMMIT = FakeGitHub::COMMIT
  # A project that reads its pre-releases' tags too.
  PROJECT = Cutter::Project.new("CHANGELOG.md", Cutter::ProjectFiles.new, Cutter::PrereleaseForm.new)
  INVOICE = Cutter::Package.new("invoice/", "CHANGELOG.md")

  def test_is_latest_when_it_is_the_highest_released
    assert latest?("v1.1.0", releases: %w[v1.0.1])
  end

  def test_is_latest_for_a_0_x_y_version_too
    assert latest?("v0.4.0", releases: %w[v0.3.2])
  end

  def test_is_not_latest_below_a_higher_release
    refute latest?("v1.0.1", releases: %w[v1.0.0 v1.1.1])
  end

  def test_is_latest_below_a_higher_tag_that_github_has_no_release_of
    assert latest?("v1.0.1", releases: %w[v1.0.0], tags: %w[v1.0.0 v1.1.0])
  end

  def test_is_latest_below_a_pre_release_of_a_higher_version
    assert latest?("v1.4.1", releases: %w[v1.4.0 v2.0.0-beta.1])
  end

  def test_is_not_latest_for_a_pre_release
    refute latest?("v2.0.0-beta.1", releases: %w[v1.4.0])
  end

  def test_is_latest_for_a_packages_release_below_a_higher_one_of_the_package
    assert latest?("invoice/v1.0.1", releases: %w[invoice/v1.1.0])
  end

  def test_is_not_latest_for_a_packages_patch_below_1_0_0_and_below_a_higher_one_of_the_package
    refute latest?("invoice/v0.11.2", releases: %w[invoice/v0.12.0])
  end

  def test_is_latest_for_a_packages_highest_0_12_release
    assert latest?("invoice/v0.12.1", releases: %w[invoice/v0.12.0])
  end

  def test_is_not_latest_for_a_name_that_is_no_version
    refute latest?("v1.0")
    refute latest?("invoice/v1.0")
  end

  private

  def latest?(name, releases: [], tags: releases)
    github = FakeGitHub.new(releases:, tags: tags.to_h { [it, COMMIT] })
    project = name.start_with?("invoice/") ? INVOICE : PROJECT
    project.tag(name).latest?(Cutter::ProjectTags.new(github, project))
  end
end
