# frozen_string_literal: true

require_relative "github/error"
require_relative "run_token_try"
require_relative "stable_branch"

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
      from == @stable.commit ? @report.there("#{StableBranch::NAME} points at #{@stable}, already.") : take(from)
    end

    def take(from)
      commit = @stable.commit
      refused = RunTokenTry.new(@github, commit).refused? { @stable.branch.point(commit) }
      refused ? take_past_refusal(from) : moved(from, "")
    end

    def take_past_refusal(from)
      problem = @github.app_problem
      # A warning, not a failure: a rerun of the release job uses the commit
      # of the run it reruns, so it runs the caller's workflow file from
      # that commit, and an App misconfigured there would stop every rerun.
      return @report.left(problem) if problem

      @github.app? ? move_with_app(from) : stay(from)
    end

    def move_with_app(from)
      @github.branch_with_app(StableBranch::NAME).point(@stable.commit)
      moved(from, WITH_APP)
    end

    def moved(from, how)
      @report.there("#{from ? "Moved stable from #{from[0, 7]} to" : 'Created stable at'} #{@stable}#{how}.")
    end

    def stay(from)
      @report.left("#{from ? "stable stays at #{from[0, 7]}" : 'Cutter created no stable'}: GitHub refused the run's " \
                   "token a branch at #{@stable}, whose workflow files differ from those on the default branch; give " \
                   "the release workflow a GitHub App with the app-id input and the app-private-key secret, or move " \
                   "stable yourself")
    end
  end
end
