# frozen_string_literal: true

require "test_helper"
require "cutter/history"
require "cutter/package"
require "support/fake_github"

class PackageHistoryTest < Minitest::Test
  URL = "1a0b0c0#{'0' * 33}".freeze
  TIME = "2b0c0d0#{'0' * 33}".freeze
  ROOT = "3c0d0e0#{'0' * 33}".freeze
  TAGGED = "4d0e0f0#{'0' * 33}".freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(trunk: [URL, TIME, ROOT, TAGGED], releases: %w[ferro-url/v0.3.0 ferro-time/v0.5.0],
                             tags: { "ferro-url/v0.3.0" => URL, "ferro-time/v0.5.0" => TIME, "v9.0.0" => ROOT })
  end

  def test_takes_the_release_before_from_the_packages_own_tags
    history = history(Cutter::Package.new("ferro-url/", "gems/url/CHANGELOG.md"))

    assert_equal "ferro-url/v0.3.0", history.latest.tag.to_s
    assert_equal "ferro-url/v0.3.0", history.latest_released.tag.to_s
  end

  def test_finds_no_release_before_a_packages_first
    history = history(Cutter::Package.new("ferro-idna/", "gems/idna/CHANGELOG.md"))

    assert_nil history.latest
    assert_nil history.latest_released
  end

  def test_takes_no_packages_tag_for_the_projects
    assert_equal "v9.0.0", history(Cutter::Project.new("CHANGELOG.md")).latest.tag.to_s
  end

  private

  def history(project) = Cutter::History.new(@github, TAGGED, Cutter::ProjectTags.new(@github, project))
end
