# frozen_string_literal: true

require "support/build_cop_test_case"

class TrialRuns
  # The CI runs on the `bisect/` branches of a bisection of `suspects`, whose
  # commits from the `first_bad`th on fail.
  # A failing trial failed again on its rerun.
  ENDINGS = { true => Cutter::BuildCop::Attempt.new(2, "failure"),
              false => Cutter::BuildCop::Attempt.new(1, "success") }.freeze
  # It failed so late that no look at it is due yet.
  TEST = Cutter::BuildCop::RedJob.new("test", :failed, BuildCopClock::LATELY)

  def initialize(suspects, first_bad)
    @order = suspects.each_with_index.to_h { |suspect, index| [suspect.sha, index] }
    @first_bad = first_bad
    @runs = {}
  end

  def size = @runs.size

  def by_branch = @runs

  def jobs = { 1 => [], 2 => [TEST], **@runs.values.flatten.to_h { [it.id, it.failed? ? [TEST] : []] } }

  def passed
    # Each job that passed started when the last failure did.
    ended = @runs.values.flatten.select(&:passed?)
    ended.to_h { [it.id, [Cutter::BuildCop::PassedJob.new("test", BuildCopClock::LATELY - JobTimes::LENGTH)]] }
  end

  def end_run_of(commit)
    id = 10 + size
    attempt = ENDINGS.fetch(failing?(commit))
    @runs["bisect/#{commit}"] = [Cutter::BuildCop::CIRun.new(id:, commit:, attempt:, url: "#{BuildCopTestCase::PAGE}/#{id}",
                                                             created: BuildCopClock::CREATED)]
  end

  private

  def failing?(commit) = @order.fetch(commit, -1) >= @first_bad
end
