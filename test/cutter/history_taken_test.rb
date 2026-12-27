# frozen_string_literal: true

require "test_helper"
require "cutter/history"
require "cutter/package"
require "support/fake_github"

class HistoryTakenTest < Minitest::Test
  EARLIER = "1a0b0c0#{'0' * 33}".freeze
  ELSEWHERE = "2b0c0d0#{'0' * 33}".freeze
  TIP = "3c0d0e0#{'0' * 33}".freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(trunk: [EARLIER, TIP], branches: { "release/1.0" => [EARLIER, ELSEWHERE] },
                             tags: { "v1.0.0" => EARLIER, "v1.0.1" => ELSEWHERE, "v1.0.2" => TIP,
                                     "invoice/v1.0.3" => ELSEWHERE })
    @project = Cutter::Project.new("CHANGELOG.md")
  end

  def test_takes_a_version_tagged_on_another_commit
    assert history(@project).taken?(@project.tag("v1.0.1"))
  end

  def test_takes_a_version_tagged_before_the_commit
    assert history(@project).taken?(@project.tag("v1.0.0"))
  end

  def test_leaves_a_version_tagged_on_the_commit_itself
    refute history(@project).taken?(@project.tag("v1.0.2"))
  end

  def test_leaves_a_version_tagged_on_a_version_commit_whose_parent_is_the_commit
    @github = FakeGitHub.new(trunk: [EARLIER, TIP], tags: { "v1.0.0" => EARLIER, "v1.0.1" => ELSEWHERE },
                             beside: { ELSEWHERE => TIP })

    refute history(@project).taken?(@project.tag("v1.0.1"))
  end

  def test_leaves_a_version_nobody_tagged
    refute history(@project).taken?(@project.tag("v1.1.0"))
  end

  def test_takes_a_version_of_a_package_by_its_own_tags_alone
    package = Cutter::Package.new("invoice/", "gems/invoice/CHANGELOG.md")
    found = history(package)

    assert found.taken?(package.tag("invoice/v1.0.3"))
    refute found.taken?(package.tag("invoice/v1.0.1"))
  end

  def test_asks_github_for_the_tags_once
    found = history(@project)
    found.taken?(@project.tag("v1.0.1"))
    found.taken?(@project.tag("v1.1.0"))

    assert_equal 1, @github.requests.count(:tags)
  end

  private

  def history(project) = Cutter::History.new(@github, TIP, Cutter::ProjectTags.new(@github, project))
end
