# frozen_string_literal: true

require "support/canned_build_cop"
require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/step_environment"

BuildCopWatchRun = Data.define(:status, :out, :requests)

class BuildCopWatchRun
  EXE = File.expand_path("../../exe/build-cop-watch", __dir__)
  # The commit of the run that the build cop started.
  STARTED = ("7" * 40).freeze
  DISPATCH = "POST #{CannedRelease::REPO}/actions/workflows/build-cop.yml/dispatches".freeze
  # The token goes in on standard input; the one in the environment is a
  # different one, which the run must not read.
  INPUTS = { "CUTTER_WORKFLOW" => "ci.yml", "CUTTER_CALLER_REF" => "trunk", "CUTTER_GITHUB_TOKEN" => "from-environment",
             "CUTTER_CALLER_WORKFLOW" => "acme/invoice/.github/workflows/build-cop.yml@refs/heads/trunk" }.freeze
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, token| runs[token] = GitHubStandIn.open { run(it, token) } }

  def self.with(token) = RUNS[token]

  def self.run(stand_in, token)
    answer(stand_in)
    StepEnvironment.open(INPUTS.merge("GITHUB_API_URL" => stand_in.url)) do |env|
      out, _err, status = ChildRuby.capture(env, EXE, stdin_data: token)
      new(status.exitstatus, out, stand_in.requests)
    end
  end

  def self.answer(stand_in)
    # One run that the run's token started is in progress, and has ended at
    # the first look.
    started = CannedBuildCop.ci_run(7, STARTED, status: "in_progress", actor: { login: "github-actions[bot]" })
    stand_in.on("GET #{CannedRelease::REPO}/actions/workflows/ci.yml/runs?", { workflow_runs: [started] })
    stand_in.on("GET #{CannedRelease::REPO}/git/ref/heads/trunk", { object: { sha: STARTED } })
    stand_in.on("GET #{CannedRelease::REPO}/actions/runs/7", { id: 7, status: "completed" })
    stand_in.on(DISPATCH, {}, 204)
  end

  def started_again = [status, requests.map(&:line).last(2), requests.last.json]

  def refused = [status, out, requests]

  def authorizations = requests.map { it.headers["authorization"] }.uniq
end
