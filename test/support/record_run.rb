# frozen_string_literal: true

require "support/bare_trunk"
require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/invoice_changelog"
require "support/step_environment"

RecordRun = Data.define(:status, :out, :err, :requests, :log, :changelog)

class RecordRun
  EXE = File.expand_path("../../exe/record", __dir__)
  WORKFLOW = "acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0"
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, token| runs[token] = GitHubStandIn.open { run(it, token) } }

  def self.with(token) = RUNS[token]

  def self.run(stand_in, token)
    answer(stand_in)
    BareTrunk.open("CHANGELOG.md" => InvoiceChangelog::TAGGED) do |trunk|
      locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => trunk.server_url }
      new(*execute(token, locations).first(3), stand_in.requests, trunk.log, trunk.file("CHANGELOG.md"))
    end
  end

  def self.answer(stand_in)
    canned = CannedRelease.new(stand_in)
    canned.tags_and_changelogs
    canned.compare(InvoiceRepository::RELEASED, InvoiceRepository::TAGGED)
    canned.compare(InvoiceRepository::TAGGED, "trunk")
    stand_in.on("POST #{CannedRelease::REPO}/actions/workflows/ci.yml/dispatches", {}, 204)
  end

  def output = out + err

  def authorizations = requests.reject { it.verb == "GET" }.map { it.headers["authorization"] }

  def self.execute(input, variables)
    # The token goes in on standard input, and a GitHub App's key, when the
    # input has one, after it; the token and the key in the environment are
    # different ones, which the run must not read. Gives the status, the
    # output, and the summary.
    environment = { "CUTTER_RECORD_COMMAND" => "", "CUTTER_WORKFLOW_REF" => WORKFLOW, "CUTTER_APP_ID" => "",
                    "CUTTER_GITHUB_TOKEN" => "from-environment", "CUTTER_APP_PRIVATE_KEY" => "key-from-environment",
                    **variables }
    StepEnvironment.open(environment) do |env|
      out, err, status = ChildRuby.capture(env, EXE, stdin_data: input)
      [status.exitstatus, out, err, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end
end
