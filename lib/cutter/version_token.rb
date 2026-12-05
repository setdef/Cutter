# frozen_string_literal: true

require_relative "branch_commit"
require_relative "hold"
require_relative "release_concerns"

module Cutter
  class VersionToken
    def initialize(github, branch)
      @github = github
      @branch = branch
      @app = nil
    end

    def app?
      # A version commit has the workflow files of the branch's tip, and the
      # default branch's tip has the default branch's, so only another
      # branch's are asked about. GitHub refuses the run's token a ref at a
      # commit whose workflow files differ from the default branch's.
      (@app ||= [!@branch.default? && @github.workflows_differ?(@branch.name)]).first
    end

    def problem
      return unless app?

      missing = @github.app_problem
      return Hold.warning(missing) if missing

      Hold.app(refused, ReleaseConcerns::WRITING) unless @github.app?
    end

    def push = app? ? BranchCommit::PushWith.new(@github.app_credentials) : BranchCommit::RunToken

    private

    def refused
      "the workflow files on #{@branch.name} differ from those on the default branch, and GitHub refuses the run's " \
        "token a push there, so Cutter writes no version files there and releases nothing: give the release " \
        "workflow a GitHub App with the app-id input and the app-private-key secret"
    end
  end
end
