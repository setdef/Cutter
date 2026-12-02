# frozen_string_literal: true

require "support/build_cop_kind"
require "support/github_stand_in"

BuildCopRun = Data.define(:status, :out, :err, :outputs, :summary, :trace, :requests, :log, :culprit)

class BuildCopRun
  MASK = /^::add-mask::.*\n/
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, kind| runs[kind] = new(*GitHubStandIn.open { BuildCopKind.run(kind, it) }) }

  def self.with(revert, token = BuildCopKind::TOKEN) = RUNS[BuildCopKind.plain(revert, token)]

  def self.with_app(revert, file = BuildCopKind::WORKFLOW) = RUNS[BuildCopKind.with_app(revert, file)]

  def self.of_workflow_change(revert) = RUNS[BuildCopKind.of_workflow_change(revert)]

  def output = out + err

  def masks = out.scan(MASK).map(&:chomp)

  def shown = [out.gsub(MASK, ""), err, summary, trace].join

  def written(secrets) = secrets.select { shown.include?(it) }

  def minted = requests.map(&:line).grep(%r{/installation\z|\A[A-Z]+ /app/})

  def result
    [status, outputs.sub(culprit, "CULPRIT"), requests.map(&:line).grep_v(/\AGET /), log.first[/\A[^<]*/].strip]
  end
end
