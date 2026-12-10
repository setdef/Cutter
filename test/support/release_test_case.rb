# frozen_string_literal: true

require "support/artifact_folder"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/artifact"
require "cutter/changelog_file"
require "cutter/folder"
require "cutter/history"
require "cutter/new_changes"
require "cutter/project"
require "cutter/publication"
require "cutter/recorded_tag"
require "cutter/release"
require "cutter/tagged_files"
require "cutter/stable_branch"
require "cutter/tag_form"

class ReleaseTestCase < Minitest::Test
  OWN_ID = 99
  COMMIT = InvoiceRepository::TAGGED
  PASSED = [Cutter::Job.new(1, "test", "success"), Cutter::Job.new(OWN_ID, "release / release", nil)].freeze
  FAILED = [Cutter::Job.new(1, "test", "failure")].freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED)
    @files = { "invoice-0.4.0.gem" => "gem" }
    @title = "Invoice"
    # Whether the release marks the prereleases it publishes.
    @marks_prereleases = true
    # How the tags are named: three numbers after the `v`, unless a test says
    # otherwise.
    @form = Cutter::TagForm.new
  end

  private

  attr_reader :github

  def github_with(**state)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, **state)
  end

  def empty_artifact = @files = {}

  def release(tag, folder)
    Cutter::Release.new(tagged: Cutter::Tagged.new(Cutter::Tag.new(tag, "", @form), COMMIT), title: @title, news:,
                        publication: publication(tag, folder), marks_prereleases: @marks_prereleases)
  end

  def publication(tag, folder)
    trunk = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", "trunk")
    named = Cutter::Tag.new(tag, "", @form)
    stable = Cutter::StableBranch.new(@github, Cutter::Tagged.new(named, COMMIT), Cutter::Project.new("CHANGELOG.md"))
    Cutter::Publication.new(Cutter::RecordedTag.new(@github, named, trunk, stable),
                            Cutter::Artifact.new("release", Cutter::Folder.new(folder), @github),
                            Cutter::TaggedFiles.new(Cutter::StatedFiles.read(@github, [], COMMIT), named))
  end

  def news
    changelog = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", COMMIT)
    Cutter::NewChanges.new(changelog, Cutter::History.new(@github, COMMIT, Cutter::Project.new("CHANGELOG.md")))
  end

  def publish(tag) = ArtifactFolder.open(@files) { |folder| release(tag, folder).publish(@github, StringIO.new) }

  def problem(tag = "v0.4.0") = ArtifactFolder.open(@files) { |folder| release(tag, folder).problem(@github, OWN_ID) }

  def published? = ArtifactFolder.open(@files) { |folder| release("v0.4.0", folder).published? }
end
