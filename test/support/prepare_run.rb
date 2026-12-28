# frozen_string_literal: true

require "support/bare_trunk"
require "support/canned_trunk"
require "support/child_ruby"
require "support/github_stand_in"
require "support/step_run"

# A run of exe/prepare for acme/invoice's trunk, on a git server in a folder
# and a stand-in for GitHub's API.
PrepareRun = Data.define(:status, :out, :err, :outputs, :kept, :requests, :log, :files)

class PrepareRun
  EXE = File.expand_path("../../exe/prepare", __dir__)
  # The files that a test may look at once the run is over.
  WRITTEN = %w[VERSION CHANGELOG.md page.txt leaked.txt].freeze
  SECRET = "secret-token"
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, token| runs[token] = GitHubStandIn.open { run(it, token) } }

  def self.with(token = SECRET) = RUNS[token]

  def self.run(stand_in, token)
    BareTrunk.open(CannedTrunk::FILES) do |trunk|
      CannedTrunk.answer(stand_in, trunk.shas.first)
      execute(stand_in, trunk, token)
    end
  end

  def self.execute(stand_in, trunk, token)
    StepEnvironment.open(variables(stand_in, trunk)) do |env|
      out, err, status = ChildRuby.capture(env, EXE, stdin_data: token)
      new(status.exitstatus, out, err, File.read(env.fetch("GITHUB_OUTPUT")),
          StepRun.noted(env.fetch("CUTTER_PREPARED")),
          stand_in.requests, trunk.log, WRITTEN.to_h { [it, trunk.file(it)] })
    end
  end

  def self.variables(stand_in, trunk)
    { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => trunk.server_url, "GITHUB_REF" => "refs/heads/trunk",
      "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => trunk.shas.first,
      "CUTTER_ISSUES" => "true",
      "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/release.yml@refs/heads/trunk" }
  end

  def given = [status, outputs]

  def idle?
    # Trunk has the one commit that it began with.
    status.zero? && log.one? && requests.empty?
  end
end
