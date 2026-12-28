# frozen_string_literal: true

require "support/bare_trunk"
require "support/billing_repository"
require "support/canned_release"
require "support/github_stand_in"
require "support/record_run"

PackagesRecordRun = Data.define(:status, :changelogs, :subjects)

class PackagesRecordRun
  # A run for trunk at 4f2a9c1 that released both gems, invoice/v0.4.0 and
  # receipt/v1.3.0, and hands both to the record step.
  VARIABLES = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
                "CUTTER_PACKAGES" => BillingRepository::PACKAGES,
                "CUTTER_RECORD_TAG" => "invoice/v0.4.0 receipt/v1.3.0",
                "CUTTER_RECORD_COMMIT" => "#{StepEnvironment::SHA} #{StepEnvironment::SHA}" }.freeze
  # The receipt gem's release before, and trunk's changelogs.
  RECEIPT = BillingRepository::HELD.fetch(:trunk).fetch(1)
  FILES = { BillingRepository::INVOICE => InvoiceChangelog::TAGGED,
            BillingRepository::RECEIPT => "## [Unreleased]\n\n### Added\n\n- `receipt print` prints it.\n" }.freeze

  def self.run = @run ||= GitHubStandIn.open { answered(it) }

  def self.answered(stand_in)
    held = BillingRepository::HELD
    CannedRelease.new(stand_in).tags_and_changelogs(
      held.merge(tags: held.fetch(:tags).merge("receipt/v1.3.0" => StepEnvironment::SHA),
                 files: held.fetch(:files).merge([BillingRepository::RECEIPT, RECEIPT] => ""))
    )
    answer(stand_in)
    BareTrunk.open(FILES) { |server| execute(stand_in, server) }
  end

  def self.answer(stand_in)
    repo = CannedRelease::REPO
    [BillingRepository::INVOICE_RELEASED, RECEIPT].each do |released|
      stand_in.on("GET #{repo}/compare/#{released}...#{StepEnvironment::SHA}?per_page=1", { status: "ahead" })
    end
    stand_in.on("GET #{repo}/compare/#{StepEnvironment::SHA}...trunk?per_page=1", { status: "ahead" })
    stand_in.on("POST #{repo}/actions/workflows/ci.yml/dispatches", {}, 204)
  end

  def self.execute(stand_in, server)
    locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => server.server_url }
    status = RecordRun.execute("secret-token", locations.merge(VARIABLES)).first
    new(status, FILES.keys.map { server.file(it) }, server.log.first(2).map { it.sub(/ <.*/, "") })
  end
end
