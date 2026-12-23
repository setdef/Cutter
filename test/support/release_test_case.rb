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
  end

  private

  attr_reader :github

  def github_with(**state)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, **state)
  end

  def empty_artifact = @files = {}

  def release(tag, folder, form = Cutter::TagForm.new)
    Cutter::Release.new(tagged: Cutter::Tagged.new(Cutter::Tag.new(tag, "", form), COMMIT), title: @title, news:,
                        publication: publication(tag, folder))
  end

  def publication(tag, folder)
    trunk = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", "trunk")
    named = Cutter::Tag.new(tag)
    stable = Cutter::StableBranch.new(@github, Cutter::Tagged.new(named, COMMIT), Cutter::Project.new("CHANGELOG.md"))
    Cutter::Publication.new(Cutter::RecordedTag.new(@github, named, trunk, stable),
                            Cutter::Artifact.new("release", Cutter::Folder.new(folder), @github),
                            Cutter::TaggedFiles.new(Cutter::StatedFiles.read(@github, [], COMMIT), named))
  end

  def news
    changelog = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", COMMIT)
    tags = Cutter::ProjectTags.new(@github, Cutter::Project.new("CHANGELOG.md"))
    Cutter::NewChanges.new(changelog, Cutter::History.new(@github, COMMIT, tags))
  end

  def publish(tag, form = Cutter::TagForm.new)
    ArtifactFolder.open(@files) { |folder| release(tag, folder, form).publish(@github, StringIO.new) }
  end

  def problem(tag = "v0.4.0") = ArtifactFolder.open(@files) { |folder| release(tag, folder).problem(@github, OWN_ID) }

  def published? = ArtifactFolder.open(@files) { |folder| release("v0.4.0", folder).published? }
end
