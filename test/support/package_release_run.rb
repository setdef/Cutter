# frozen_string_literal: true

require "support/billing_repository"
require "support/canned_release"
require "support/github_stand_in"
require "support/passing_release"
require "support/release_run"

module PackageReleaseRun
  REPO = CannedRelease::REPO
  TAG = "a" * 40
  # The variables of the run for the invoice gem's tag, in a repository of
  # two gems.
  VARIABLES = { "GITHUB_REF_NAME" => "invoice/v0.4.0", "CUTTER_PACKAGES" => BillingRepository::PACKAGES }.freeze
  # GitHub's answers for that run, besides the tags, the changelogs, the
  # jobs, and the publishing. A tag's name keeps its slash in each path.
  ANSWERS = {
    "GET #{REPO}/git/ref/tags/invoice/v0.4.0" => { object: { type: "tag", sha: TAG } },
    "GET #{REPO}/git/tags/#{TAG}" => { object: { type: "commit", sha: StepEnvironment::SHA } },
    "GET #{REPO}/compare/#{StepEnvironment::SHA}...trunk?per_page=1" => { status: "ahead" },
    "GET #{REPO}/compare/#{BillingRepository::INVOICE_RELEASED}...#{StepEnvironment::SHA}?per_page=1" =>
      { status: "ahead" },
    "GET #{REPO}/releases/tags/invoice/v0.3.2" => { id: 4 }
  }.freeze

  def self.run = @run ||= GitHubStandIn.open { answered(it) }

  def self.answered(stand_in)
    PassingRelease.answer(CannedRelease.new(stand_in), BillingRepository::HELD)
    ANSWERS.each { |line, body| stand_in.on(line, body) }
    out, err, status = ReleaseRun.execute(stand_in.url, "secret-token", VARIABLES)
    ReleaseRun.new(status.exitstatus, out, err, stand_in.requests)
  end
end
