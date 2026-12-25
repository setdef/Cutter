# frozen_string_literal: true

require_relative "previewed_branches"

module Cutter
  class Trigger
    # The events whose runs Cutter looks at.
    EVENTS = %w[push workflow_dispatch].freeze

    def initialize(env)
      @env = env
    end

    def admit(passed:, stopped:)
      return passed.call("Cutter does nothing in a run for a pull request.") if event == "pull_request"

      reason = refusal
      reason ? stopped.call(reason) : yield
    end

    def notice(packages)
      previewed = PreviewedBranches.new(packages)
      return if tag? || previewed.include?(name)

      "Cutter previews nothing for the branch #{name}, since it previews only #{previewed}."
    end

    private

    def refusal
      return "this workflow runs for a branch or a tag, not for #{event}" unless EVENTS.include?(event)

      tag_refusal if tag?
    end

    def event = @env.fetch("GITHUB_EVENT_NAME")

    def name = @env.fetch("GITHUB_REF_NAME")

    def tag? = @env.fetch("GITHUB_REF_TYPE") == "tag"

    def tag_refusal
      return if event == "push"

      "#{name} is released by a push of its tag, not by #{event}; push the tag, or rerun the run its push started"
    end
  end
end
