# frozen_string_literal: true

require "support/bare_trunk"
require "support/build_cop_child"
require "support/canned_build_cop"
require "support/github_stand_in"

BuildCopRun = Data.define(:status, :out, :err, :outputs, :requests, :log, :culprit)

class BuildCopRun
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, key| runs[key] = GitHubStandIn.open { run(it, key) } }

  def self.with(revert, token = "secret-token") = RUNS[{ revert:, token: }]

  def self.run(stand_in, key)
    # Trunk passed on its first commit, and failed twice on its second.
    BareTrunk.open("lib/invoice.rb" => "csv = true\n") do |trunk|
      trunk.push({ "lib/invoice.rb" => "csv = false\n" }, "feat: writes CSV")
      broke, passed = trunk.shas
      CannedBuildCop.new(stand_in, broke:, passed:).answer
      new(*BuildCopChild.run(stand_in.url, trunk.server_url, key), stand_in.requests, trunk.log, broke)
    end
  end

  def output = out + err

  def result
    [status, outputs.sub(culprit, "CULPRIT"), requests.map(&:line).grep_v(/\AGET /), log.first[/\A[^<]*/].strip]
  end
end
