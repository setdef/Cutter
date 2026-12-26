# frozen_string_literal: true

require_relative "hold"
require_relative "release_concerns"

module Cutter
  class VersionToken
    def initialize(github, branch)
      @github = github
      @branch = branch
      @refusal = ""
    end

    def call(checkout)
      answer = checkout.push
      # A version commit has the workflow files of the branch's tip, which
      # GitHub takes from the run's token. Where it refuses them all the same,
      # only files that differ from the default branch's can be the cause.
      @refusal = answer.refused? && @github.workflows_differ?(@branch) ? answer.problem.to_s : ""
      app? && !problem ? checkout.push_with(@github.app_credentials) : answer
    end

    def app? = !@refusal.empty?

    def problem
      return unless app?

      missing = @github.app_problem
      return Hold.warning(missing) if missing

      Hold.app(wanting, ReleaseConcerns::WRITING) unless @github.app?
    end

    private

    def wanting
      "#{@refusal}, and the workflow files there differ from those on the default branch, so Cutter writes no " \
        "version files there and releases nothing: give the release workflow a GitHub App with the app-id input and " \
        "the app-private-key secret"
    end
  end
end
