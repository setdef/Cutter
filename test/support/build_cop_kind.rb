# frozen_string_literal: true

require "support/bare_trunk"
require "support/build_cop_child"
require "support/canned_app"
require "support/canned_build_cop"
require "support/canned_issues"
require "support/refused_push"

# A kind of run of exe/build-cop: whether it reverts, the token on standard
# input, whether it has a GitHub App, the file GitHub says the commit that
# broke trunk changes, and more of its environment.
BuildCopKind = Data.define(:revert, :token, :app, :file, :more)

class BuildCopKind
  CODE = "lib/invoice.rb"
  WORKFLOW = ".github/workflows/ci.yml"
  TOKEN = "secret-token"

  def self.plain(revert, token) = new(revert, token, false, CODE)

  def self.with_app(revert, file) = new(revert, TOKEN, true, file)

  def self.of_workflow_change(revert) = new(revert, TOKEN, false, WORKFLOW)

  def self.filing
    # A run that reports a workflow change, with issues on.
    new(true, TOKEN, false, WORKFLOW, { "CUTTER_ISSUES" => "true" })
  end

  def initialize(revert:, token:, app:, file:, more: {}) = super

  def self.run(kind, stand_in)
    # Gives what BuildCopRun holds of the run.
    BareTrunk.open(CODE => "csv = true\n") do |trunk|
      trunk.push({ CODE => "csv = false\n" }, "feat: writes CSV")
      broke = kind.answer(stand_in, trunk.shas)
      # GitHub refuses the run's token a workflow file no branch's tip has.
      RefusedPush.once(trunk.url) if kind.file == WORKFLOW
      [*BuildCopChild.run(stand_in.url, trunk.server_url, kind), stand_in.requests, trunk.log, broke]
    end
  end

  def answer(stand_in, shas)
    # Trunk passed on the older commit, and failed twice on the newer. The
    # stand-in answers for a GitHub App whether the run has one or not.
    broke, passed = shas
    CannedBuildCop.new(stand_in, broke:, passed:, file:).answer
    CannedApp.answer(stand_in)
    CannedIssues.answer(stand_in)
    broke
  end
end
