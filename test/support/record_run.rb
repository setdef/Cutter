# frozen_string_literal: true

require "open3"
require "support/bare_trunk"
require "support/canned_release"
require "support/github_stand_in"
require "support/invoice_changelog"
require "support/release_run"
require "support/step_environment"

RecordRun = Data.define(:status, :out, :err, :requests, :log, :changelog)

# One run of exe/record as release.yml runs it, after the release of v0.4.0:
# in a Ruby of its own, with no gems but the standard library's, against a
# GitHubStandIn and a BareTrunk whose changelog is the tagged commit's. It
# holds the exit status, what the run wrote, the requests the stand-in
# received, and trunk's commits and changelog afterward.
class RecordRun
  EXE = File.expand_path("../../exe/record", __dir__)
  WORKFLOW = "acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0"
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, token| runs[token] = GitHubStandIn.open { run(it, token) } }

  # Returns the run, which reads `token` from its standard input, and finds
  # a different one in its environment, which it must not read.
  def self.with(token) = RUNS[token]

  def self.run(stand_in, token)
    answer(stand_in)
    BareTrunk.open("CHANGELOG.md" => InvoiceChangelog::TAGGED) do |trunk|
      new(*execute(stand_in.url, trunk.server_url, token), stand_in.requests, trunk.log, trunk.file("CHANGELOG.md"))
    end
  end

  # Answers with InvoiceRepository's tags and history, and starts the
  # caller's CI workflow.
  def self.answer(stand_in)
    canned = CannedRelease.new(stand_in)
    canned.tags_and_changelogs
    canned.compare(InvoiceRepository::RELEASED, InvoiceRepository::TAGGED)
    stand_in.on("POST #{CannedRelease::REPO}/actions/workflows/ci.yml/dispatches", {}, 204)
  end

  def output = out + err

  # The Authorization header of each request that changed something.
  def authorizations = requests.reject { it.verb == "GET" }.map { it.headers["authorization"] }

  def self.execute(api_url, server_url, token)
    environment = ReleaseRun::UNBUNDLED.merge("GITHUB_API_URL" => api_url, "GITHUB_SERVER_URL" => server_url,
                                              "CUTTER_RECORD_COMMAND" => "", "CUTTER_WORKFLOW_REF" => WORKFLOW,
                                              "CUTTER_GITHUB_TOKEN" => "from-environment")
    StepEnvironment.open(environment) do |env|
      out, err, status = Open3.capture3(env, Gem.ruby, EXE, stdin_data: token)
      [status.exitstatus, out, err]
    end
  end
end
