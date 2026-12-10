# frozen_string_literal: true

require "support/issue_changes"
require "support/untagged_test_case"

class DeclaredTestCase < UntaggedTestCase
  include IssueChanges

  # A run for trunk at acme/rubies' commit 4f2a9c1, whose settings take the
  # version from the pin of Ruby's source, and whose changelog lists an
  # entry since its release v4.1.0-1, on the commit before.
  RELEASED = InvoiceRepository::RELEASED
  SETTINGS = <<~YAML
    version-from:
      path: runtime/sources.yml
      below: "ruby:"
      before: "  version: "
      after: ""
  YAML
  CHANGELOG = <<~MARKDOWN
    ## [Unreleased]

    ### Fixed

    - The Linux build links libyaml statically.
  MARKDOWN
  LATER = "#{CHANGELOG}\n### Added\n\n- A build for aarch64 Linux.\n".freeze
  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze

  def initialize(name)
    super
    @tags = { "v4.1.0-1" => RELEASED }
    @releases = ["v4.1.0-1"]
    @changelog = LATER
    @pin = "4.1.0"
    @settings = SETTINGS
    @found = {}
  end

  private

  def run_declared(overrides = {}, tags: [tag_of_run])
    @github = FakeGitHub.new(**HELD, tags: @tags, releases: @releases, files:, jobs: PASSED)
    run_untagged(overrides, record: { tags: })
  end

  def files
    { ["CHANGELOG.md", RELEASED] => CHANGELOG, ["CHANGELOG.md", SHA] => @changelog,
      [".config/cutter.yml", SHA] => @settings, ["runtime/sources.yml", SHA] => pin_text,
      **@found.to_h { |path, text| [[path, RELEASED], text] }, **@found.to_h { |path, text| [[path, SHA], text] } }
      .compact
  end

  def pin_text = @pin && "ruby:\n  version: #{@pin}\n  sha256: 7d3e\n"

  def tag_of_run = "v4.1.0-2"

  def created = github.created.map(&:tag)
end
