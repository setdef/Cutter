# frozen_string_literal: true

require "support/bare_trunk"
require "support/billing_repository"
require "support/canned_release"
require "support/github_stand_in"
require "support/record_run"

PackageRecordRun = Data.define(:status, :changelogs, :version, :subject)

class PackageRecordRun
  REPO = CannedRelease::REPO
  # The record step's variables for the run of the invoice gem's tag, whose
  # record-command writes what it was given where the commit carries it.
  VARIABLES = {
    "GITHUB_REF_NAME" => "invoice/v0.4.0", "CUTTER_PACKAGES" => BillingRepository::PACKAGES,
    "CUTTER_RECORD_COMMAND" => 'printf "%s %s %s\n" "$CUTTER_TAG_PREFIX" "$CUTTER_VERSION" ' \
                               '"$CUTTER_CHANGELOG" > VERSION'
  }.freeze
  FILES = { BillingRepository::INVOICE => InvoiceChangelog::TAGGED,
            BillingRepository::RECEIPT => "## [Unreleased]\n\n### Added\n\n- `receipt print` prints it.\n" }.freeze
  # GitHub's answers besides the tags and the changelogs.
  ANSWERS = {
    "GET #{REPO}/compare/#{BillingRepository::INVOICE_RELEASED}...#{StepEnvironment::SHA}?per_page=1" =>
      [{ status: "ahead" }, 200],
    "GET #{REPO}/compare/#{StepEnvironment::SHA}...trunk?per_page=1" => [{ status: "ahead" }, 200],
    "GET #{REPO}/releases/tags/invoice/v0.3.2" => [{ id: 4 }, 200],
    "POST #{REPO}/actions/workflows/ci.yml/dispatches" => [{}, 204]
  }.freeze

  def self.run = @run ||= GitHubStandIn.open { answered(it) }

  def self.answered(stand_in)
    CannedRelease.new(stand_in).tags_and_changelogs(BillingRepository::HELD)
    ANSWERS.each { |line, (body, status)| stand_in.on(line, body, status) }
    BareTrunk.open(FILES) { |server| execute(stand_in, server) }
  end

  def self.execute(stand_in, server)
    locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => server.server_url }
    status = RecordRun.execute("secret-token", locations.merge(VARIABLES)).first
    new(status, FILES.keys.map { server.file(it) }, server.file("VERSION"), server.log.first)
  end
end
