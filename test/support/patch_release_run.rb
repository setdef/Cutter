# frozen_string_literal: true

require "support/canned_release"
require "support/github_stand_in"
require "support/passing_release"
require "support/patch_scenario"
require "support/release_run"

module PatchReleaseRun
  REPO = CannedRelease::REPO
  TAG = "a" * 40

  def self.run(scenario = PatchScenario::PROJECT) = runs[scenario]

  def self.runs = @runs ||= Hash.new { |runs, scenario| runs[scenario] = performed(scenario) }

  def self.performed(scenario) = GitHubStandIn.open { answered(it, scenario) }

  def self.answered(stand_in, scenario)
    PassingRelease.answer(CannedRelease.new(stand_in), scenario.repository::HELD)
    answers(scenario).each { |line, body| stand_in.on(line, body) }
    out, err, status = ReleaseRun.execute(stand_in.url, "secret-token", scenario.variables)
    ReleaseRun.new(status.exitstatus, out, err, stand_in.requests)
  end

  def self.answers(scenario)
    repository = scenario.repository
    # The tagged commit isn't on trunk, so GitHub answers its comparison with
    # trunk with 404, as the stand-in does for any line it isn't told.
    {
      "GET #{REPO}/git/ref/tags/#{scenario.tag}" => { object: { type: "tag", sha: TAG } },
      "GET #{REPO}/git/tags/#{TAG}" => { object: { type: "commit", sha: repository::TAGGED } },
      "GET #{REPO}/compare/#{repository::TAGGED}...#{repository::BRANCH}?per_page=1" => { status: "identical" },
      "GET #{REPO}/compare/#{repository::RELEASED}...#{repository::TAGGED}?per_page=1" => { status: "ahead" },
      "GET #{REPO}/releases/tags/#{scenario.previous}" => { id: 3 }
    }
  end
end
