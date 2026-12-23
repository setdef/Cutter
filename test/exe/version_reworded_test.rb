# frozen_string_literal: true

require "test_helper"
require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/step_environment"

class VersionRewordedTest < Minitest::Test
  RELEASED = InvoiceRepository::RELEASED
  TAGGED = InvoiceRepository::TAGGED
  # Trunk once a commit of documentation reworded v0.3.2's one entry.
  FILES = { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
            ["CHANGELOG.md", TAGGED] => InvoiceChangelog::RELEASED.sub("with no lines", "without lines") }.freeze
  COMMIT = { sha: TAGGED, commit: { message: "docs: reword" }, parents: [{ sha: RELEASED }] }.freeze
  VARIABLES = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "CUTTER_VERSION_RECORD" => File::NULL,
                "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}" }.freeze

  def self.answer(stand_in)
    canned = CannedRelease.new(stand_in)
    canned.history
    canned.tags_and_changelogs(InvoiceRepository::HELD.merge(files: FILES))
    { "compare/#{RELEASED}...#{TAGGED}" => { commits: [COMMIT] },
      "commits/#{TAGGED}" => { files: [{ filename: "CHANGELOG.md" }] } }.each do |path, answer|
      stand_in.on("GET #{CannedRelease::REPO}/#{path}?per_page=100", answer)
    end
  end

  def test_names_no_version_for_an_entry_that_was_only_reworded
    assert_equal [0, "commit=\nversion=\ntag=\nversions={}\n"], ran
  end

  private

  def ran
    GitHubStandIn.open do |stand_in|
      self.class.answer(stand_in)
      StepEnvironment.open(VARIABLES.merge("GITHUB_API_URL" => stand_in.url)) { outcome(it) }
    end
  end

  def outcome(env)
    _, _, status = ChildRuby.capture(env, File.expand_path("../../exe/version", __dir__), stdin_data: "secret-token")
    [status.exitstatus, File.read(env.fetch("GITHUB_OUTPUT"))]
  end
end
