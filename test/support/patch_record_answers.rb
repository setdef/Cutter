# frozen_string_literal: true

require "support/canned_release"
require "support/patch_scenario"

module PatchRecordAnswers
  REPO = CannedRelease::REPO

  def self.for(scenario)
    repository = scenario.repository
    {
      "GET #{REPO}/compare/#{repository::RELEASED}...#{repository::TAGGED}?per_page=1" => [{ status: "ahead" }, 200],
      "GET #{REPO}/compare/#{repository::TAGGED}...#{scenario.branch}?per_page=1" => [{ status: "identical" }, 200],
      "GET #{REPO}/releases/tags/#{scenario.previous}" => [{ id: 3 }, 200],
      "POST #{REPO}/actions/workflows/ci.yml/dispatches" => [{}, 204],
      # stable points at the tagged commit already, so the run moves nothing.
      "GET #{REPO}/git/ref/heads/stable" => [{ object: { type: "commit", sha: repository::TAGGED } }, 200]
    }
  end
end
