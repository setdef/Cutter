# frozen_string_literal: true

require_relative "hold"
require_relative "run_token_try"

module Cutter
  class DifferingWorkflows
    def initialize(github, commit, branch)
      @github = github
      @commit = commit
      @branch = branch
    end

    def refuse?(&) = RunTokenTry.new(@github, @commit).refused?(&)

    def hold
      # On the default branch the next commit has the default branch's workflow
      # files, so its run releases the changes and no person has to act.
      @branch.default? ? Hold.notice(transient) : Hold.app(refused)
    end

    private

    def transient = "#{differing}: #{@branch.name} is the default branch, so the next commit's run releases its changes"

    def refused
      "#{differing}: a later commit's run releases its changes, or give the release workflow a GitHub App with " \
        "the app-id input and the app-private-key secret"
    end

    def differing
      short = @commit[0, 7]
      "GitHub refused the run's token a tag at #{short}, whose workflow files differ from those on the default " \
        "branch, so Cutter releases nothing from #{short}"
    end
  end
end
