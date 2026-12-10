# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_concerns"
require_relative "stable_branch"

module Cutter
  class StableMove
    ADVICE = "a later run of the release job moves stable"
    WITH_APP = ", with the GitHub App's token, since the workflow files there differ from those on the default branch"

    def initialize(stable, github, step, tally)
      @stable = stable
      @github = github
      @step = step
      @tally = tally
    end

    def run
      @stable.due? ? point : 0
    rescue GitHub::Error
      refused(GitHub::Error.caught)
    end

    private

    def point
      from = @stable.branch.commit
      from == @stable.commit ? there("#{StableBranch::NAME} points at #{@stable}, already.") : take(from)
    end

    def take(from)
      # GitHub refuses the run's token a branch at a commit whose workflow
      # files differ from the default branch's, and only then is the App's
      # token needed.
      return move(@stable.branch, from, "") unless @github.workflows_differ?(@stable.commit)

      problem = @github.app_problem
      # A warning, not a failure: a rerun of the release job uses the commit
      # of the run it reruns, so it runs the caller's workflow file from
      # that commit, and an App misconfigured there would stop every rerun.
      return left(problem) if problem

      @github.app? ? move(@github.branch_with_app(StableBranch::NAME), from, WITH_APP) : stay(from)
    end

    def move(branch, from, how)
      branch.point(@stable.commit)
      there("#{from ? "Moved stable from #{from[0, 7]} to" : 'Created stable at'} #{@stable}#{how}.")
    end

    def there(summary)
      @tally.gone(ReleaseConcerns::STABLE)
      done(summary)
    end

    def refused(error)
      message = "#{error}; #{ADVICE}"
      # GitHub answers a request it refuses for the setup with a 4xx, which
      # every later run gets too; a 5xx or no answer, a later run may not.
      error.repeats? ? left(message) : stop(message)
    end

    def left(message)
      @tally.left(ReleaseConcerns.stable(message))
      stop(message)
    end

    def stay(from)
      message = "#{from ? "stable stays at #{from[0, 7]}" : 'Cutter created no stable'}: the workflow files at " \
                "#{@stable}, differ from those on the default branch, and GitHub refuses the run's token a branch " \
                "at such a commit; give the release workflow a GitHub App with the app-id input and the " \
                "app-private-key secret, or move stable yourself"
      left(message)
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
