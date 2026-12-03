# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "stable_branch"

module Cutter
  class StableMove
    ADVICE = "a later run of the release job moves stable"
    WITH_APP = ", with the GitHub App's token, since the workflow files there differ from those on the default branch"

    def initialize(stable, github, step)
      @stable = stable
      @github = github
      @step = step
    end

    def run
      return 0 unless @stable.due?

      from = @stable.branch.commit
      from == @stable.commit ? done("#{StableBranch::NAME} points at #{@stable}, already.") : take(from)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; #{ADVICE}")
    end

    private

    def take(from)
      # GitHub refuses the run's token a branch at a commit whose workflow
      # files differ from the default branch's, and only then is the App's
      # token needed.
      return move(@stable.branch, from, "") unless @github.workflows_differ?(@stable.commit)

      problem = @github.app_problem
      return stop(problem) if problem

      @github.app? ? move(@github.branch_with_app(StableBranch::NAME), from, WITH_APP) : stay(from)
    end

    def move(branch, from, how)
      branch.point(@stable.commit)
      done("#{from ? "Moved stable from #{from[0, 7]} to" : 'Created stable at'} #{@stable}#{how}.")
    end

    def stay(from)
      message = "#{from ? "stable stays at #{from[0, 7]}" : 'Cutter created no stable'}: the workflow files at " \
                "#{@stable}, differ from those on the default branch, and GitHub refuses the run's token a branch " \
                "at such a commit; give the release workflow a GitHub App with the app-id input and the " \
                "app-private-key secret, or move stable yourself"
      @step.warning(message)
      done(message)
    end

    def done(summary)
      @step.summarize(summary)
      0
    end

    def stop(message)
      # The release is published and recorded, and a later run moves stable
      # while it lags, so the warning says what is left, and no run fails.
      @step.warning(message)
      done(message)
    end
  end
end
