# frozen_string_literal: true

require_relative "hold"

module Cutter
  class DifferingWorkflows
    def initialize(github, commit, branch)
      @github = github
      @commit = commit
      @branch = branch
      @differs = nil
    end

    def differs? = (@differs ||= [@github.workflows_differ?(@commit)]).first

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
      "the workflow files at #{short} differ from those on the default branch, and GitHub refuses the run's " \
        "token a tag at such a commit, so Cutter releases nothing from #{short}"
    end
  end
end
