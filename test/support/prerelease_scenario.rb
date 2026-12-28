# frozen_string_literal: true

require "support/fake_github"
require "support/invoice_repository"
require "cutter/changelog_calls"
require "cutter/project"
require "cutter/project_news"
require "cutter/tag_form"

module PrereleaseScenario
  # A project with `breaking: pre-release` in acme/invoice, whose trunk is
  # InvoiceRepository's RELEASED, then TAGGED, whose changelog adds a
  # breaking entry, or FIRST before both.
  FIRST = "1a0b0c0#{'0' * 33}".freeze
  PROJECT = Cutter::Project.new("CHANGELOG.md", Cutter::ProjectFiles.new, Cutter::PrereleaseForm.new)
  # On a trunk of three commits, v1.4.0 at FIRST lists the fix,
  # v2.0.0-beta.1 at RELEASED adds the breaking change, and TAGGED adds a
  # feature after it.
  BREAKING = <<~MARKDOWN
    ## [Unreleased]

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN
  THREE = { ["CHANGELOG.md", FIRST] => InvoiceChangelog::RELEASED,
            ["CHANGELOG.md", InvoiceRepository::RELEASED] => BREAKING }.freeze

  def self.github(tags, releases = tags.keys, files: {})
    FakeGitHub.new(**InvoiceRepository::HELD, tags:, releases:,
                                              files: InvoiceRepository::HELD.fetch(:files).merge(files))
  end

  def self.three(tags: { "v1.4.0" => FIRST, "v2.0.0-beta.1" => InvoiceRepository::RELEASED }, files: {})
    trunk = [FIRST, InvoiceRepository::RELEASED, InvoiceRepository::TAGGED]
    FakeGitHub.new(**InvoiceRepository::HELD, trunk:, tags:, releases: tags.keys,
                                              files: InvoiceRepository::HELD.fetch(:files).merge(THREE, files))
  end

  def self.news(github, tag = nil) = Cutter::ProjectNews.new(github, PROJECT).at(InvoiceRepository::TAGGED, tag)

  def self.called(github) = Cutter::ChangelogCalls.of(news(github)).version.to_s

  def self.problem(github) = news(github).problem

  def self.major
    # The news of a person's tag v2.0.0 on the commit of v2.0.0-beta.1.
    tagged = InvoiceRepository::TAGGED
    news(three(tags: { "v1.4.0" => FIRST, "v2.0.0-beta.1" => tagged, "v2.0.0" => tagged }), PROJECT.tag("v2.0.0"))
  end
end
