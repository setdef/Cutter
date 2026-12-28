# frozen_string_literal: true

require "support/canned_release"
require "support/patch_scenario"

module PatchRecordAnswers
  # GitHub's comparison of a fix with the commit it was made on.
  BEHIND = { status: "behind", merge_base_commit: { sha: "0" * 40 },
             base_commit: { sha: "1" * 40, commit: { message: "fix: void" }, parents: [] } }.freeze

  REPO = CannedRelease::REPO

  def self.for(scenario)
    repository = scenario.repository
    {
      "GET #{REPO}/compare/#{repository::RELEASED}...#{repository::TAGGED}?per_page=1" => [{ status: "ahead" }, 200],
      # The release branch is cut at v1.0.0, so the record asks what came
      # before that release too.
      "GET #{REPO}/compare/#{repository::TAGGED}...#{repository::RELEASED}?per_page=1" => [BEHIND, 200],
      "GET #{REPO}/compare/#{repository::TAGGED}...#{scenario.branch}?per_page=1" => [{ status: "identical" }, 200],
      "GET #{REPO}/releases/tags/#{scenario.previous}" => [{ id: 3, published_at: "2026-11-01T09:30:00Z" }, 200],
      "POST #{REPO}/actions/workflows/ci.yml/dispatches" => [{}, 204],
      # stable points at the tagged commit already, so the run moves nothing.
      "GET #{REPO}/git/ref/heads/stable" => [{ object: { type: "commit", sha: repository::TAGGED } }, 200]
    }
  end
end
