# frozen_string_literal: true

require "test_helper"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/changelog_file"
require "cutter/recorded_tag"
require "cutter/stable_branch"
require "cutter/project"
require "cutter/tagged"
require "cutter/tag"

class RecordedTagTest < Minitest::Test
  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD)
  end

  def test_has_no_problem_when_github_has_no_release_of_the_tag
    assert_nil check.problem
  end

  def test_has_no_problem_when_trunk_has_no_heading_for_the_published_release
    github_with(InvoiceRepository::UNRECORDED)

    assert_nil check.problem
  end

  def test_stops_when_trunk_has_a_heading_for_the_published_release
    github_with(InvoiceRepository::RECORDED)

    assert_equal "GitHub has a release v0.4.0 already", check.problem
  end

  def test_is_published_when_github_has_a_release_of_the_tag
    github_with(InvoiceRepository::UNRECORDED)

    assert_predicate check, :published?
  end

  def test_is_not_published_when_github_has_none
    refute_predicate check, :published?
  end

  def test_asks_github_once_for_a_release_it_has
    github_with(InvoiceRepository::UNRECORDED)

    assert_equal 1, questions
  end

  def test_asks_github_once_for_a_release_it_has_not
    assert_equal 1, questions
  end

  private

  def github_with(state) = @github = FakeGitHub.new(**state)

  def check
    trunk = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", "trunk")
    tag = Cutter::Tag.new("v0.4.0")
    stable = Cutter::StableBranch.new(@github, Cutter::Tagged.new(tag, "a" * 40), Cutter::Project.new("CHANGELOG.md"))
    Cutter::RecordedTag.new(@github, tag, trunk, stable)
  end

  def questions
    published = check
    2.times { published.published? }
    @github.requests.count(:release?)
  end
end
