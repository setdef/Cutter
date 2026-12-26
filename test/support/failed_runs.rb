# frozen_string_literal: true

require "cutter/build_cop/attempt"
require "cutter/build_cop/ci_run"
require "support/ci_records"

class FailedRuns
  # The CI runs of a commit, each of which failed in the attempt numbered
  # `attempt`.

  def initialize(commit, attempt)
    @commit = commit.sha
    @attempt = Cutter::BuildCop::Attempt.new(attempt, "failure")
  end

  def at(created, id)
    # Returns the run with that ID, which GitHub created then.
    Cutter::BuildCop::CIRun.new(id:, commit: @commit, attempt: @attempt, url: "#{CIRecords::PAGE}/#{id}", created:)
  end
end
