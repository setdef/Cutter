# frozen_string_literal: true

require_relative "github/error"
require_relative "run_token_try"
require_relative "stable_said"

module Cutter
  class StableMove
    WITH_APP = ", with the GitHub App's token, since GitHub refused the run's token a branch there"

    def initialize(stable, github, report)
      @stable = stable
      @github = github
      @report = report
    end

    def run
      @stable.due? ? point : 0
    rescue GitHub::Error
      @report.failed(GitHub::Error.caught)
    end

    private

    def point
      from = @stable.branch.commit
      said = StableSaid.new(@stable, from)
      return @report.there(said.there) if from == @stable.commit

      @stable.released? ? take(said) : @report.foreign(said.foreign)
    end

    def take(said)
      commit = @stable.commit
      refused = RunTokenTry.new(@github, commit).refused? { @stable.branch.point(commit) }
      refused ? take_past_refusal(said) : @report.there(said.moved(""))
    end

    def take_past_refusal(said)
      problem = @github.app_problem
      # A warning, not a failure: a rerun of the release job uses the commit
      # of the run it reruns, so it runs the caller's workflow file from
      # that commit, and an App misconfigured there would stop every rerun.
      return @report.left(problem) if problem

      @github.app? ? move_with_app(said) : @report.left(said.stays)
    end

    def move_with_app(said)
      @github.branch_with_app(@stable.name).point(@stable.commit)
      @report.there(said.moved(WITH_APP))
    end
  end
end
