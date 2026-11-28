# frozen_string_literal: true

require "support/artifact_folder"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/changelog_file"
require "cutter/history"
require "cutter/new_changes"
require "cutter/publication"
require "cutter/recorded_tag"
require "cutter/release"

# The tests of Cutter::Release. Each test releases a tag of Invoice on the
# commit InvoiceRepository::TAGGED from a FakeGitHub of InvoiceRepository
# whose run passed, with an artifact that holds one gem, unless
# the test changes them first.
class ReleaseTestCase < Minitest::Test
  OWN_ID = 99
  COMMIT = InvoiceRepository::TAGGED
  PASSED = [Cutter::Job.new(1, "test", "success"), Cutter::Job.new(OWN_ID, "release / release", nil)].freeze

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

  def release(tag, folder)
    Cutter::Release.new(tagged: Cutter::Tagged.new(Cutter::Tag.new(tag), COMMIT), title: @title, news:,
                        publication: publication(tag, folder))
  end

  def publication(tag, folder)
    trunk = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", "trunk")
    Cutter::Publication.new(Cutter::RecordedTag.new(@github, Cutter::Tag.new(tag), trunk),
                            Cutter::Artifact.new("release", folder, @github))
  end

  def news
    changelog = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", COMMIT)
    Cutter::NewChanges.new(changelog, Cutter::History.new(@github, COMMIT))
  end

  def publish(tag) = ArtifactFolder.open(@files) { |folder| release(tag, folder).publish(@github, StringIO.new) }

  def problem(tag = "v0.4.0") = ArtifactFolder.open(@files) { |folder| release(tag, folder).problem(@github, OWN_ID) }

  def published? = ArtifactFolder.open(@files) { |folder| release("v0.4.0", folder).published? }
end
