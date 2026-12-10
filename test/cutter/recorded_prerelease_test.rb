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

class RecordedPrereleaseTest < Minitest::Test
  BETA = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)
  PROJECT = Cutter::Project.new("CHANGELOG.md", Cutter::UndeclaredFiles.new, BETA)
  COMMIT = "a" * 40

  def test_counts_a_published_pre_release_as_finished_with_no_heading_on_trunk
    github = FakeGitHub.new(**InvoiceRepository::UNRECORDED, releases: ["v0.3.2", "v2.0.0-beta.1"])

    assert_predicate recorded(github, "v2.0.0-beta.1"), :finished?
  end

  def test_publishes_a_pre_release_with_no_record
    assert_equal([false, true], %w[v2.0.0-beta.1 v1.5.0].map { self.class.tagged(it).published.fetch(:record) })
  end

  def test_moves_stable_past_a_published_pre_release_of_a_higher_version
    github = FakeGitHub.new(trunk: [COMMIT], tags: { "v1.4.6" => COMMIT, "v2.0.0-beta.1" => "b" * 40 },
                            releases: ["v1.4.6", "v2.0.0-beta.1"])

    assert_predicate Cutter::StableBranch.new(github, self.class.tagged("v1.4.6"), PROJECT), :due?
  end

  def self.tagged(name) = Cutter::Tagged.new(PROJECT.tag(name), COMMIT)

  private

  def recorded(github, name)
    trunk = Cutter::ChangelogFile.new(github, "CHANGELOG.md", "trunk")
    stable = Cutter::StableBranch.new(github, self.class.tagged(name), PROJECT)
    Cutter::RecordedTag.new(github, PROJECT.tag(name), trunk, stable)
  end
end
