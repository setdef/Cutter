# frozen_string_literal: true

require "support/fake_github"
require "support/invoice_repository"
require "cutter/changelog_file"
require "cutter/history"
require "cutter/new_changes"
require "cutter/project"
require "cutter/project_tags"

class NewsTestCase < Minitest::Test
  # What acme/invoice's commit 4f2a9c1 has that v0.3.2 lacked.
  COMMIT = InvoiceRepository::TAGGED

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD)
  end

  private

  attr_reader :github

  def github_with(**state)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, **state)
  end

  def news
    changelog = Cutter::ChangelogFile.new(@github, "CHANGELOG.md", COMMIT)
    tags = Cutter::ProjectTags.new(@github, Cutter::Project.new("CHANGELOG.md"))
    Cutter::NewChanges.new(changelog, Cutter::History.new(@github, COMMIT, tags))
  end
end
