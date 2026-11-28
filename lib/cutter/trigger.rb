# frozen_string_literal: true

module Cutter
  class Trigger
    # The events whose runs Cutter looks at.
    EVENTS = %w[push workflow_dispatch].freeze
    # A branch of fixes to one minor version, such as `release/1.0`, whose
    # numbers have no leading zero, as a tag's don't.
    RELEASE_BRANCH = %r{\Arelease/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z}

    def initialize(env)
      @env = env
    end

    def refusal
      return "this workflow runs for a branch or a tag, not for #{event}" unless EVENTS.include?(event)

      tag? ? tag_refusal : branch_refusal
    end

    private

    def event = @env.fetch("GITHUB_EVENT_NAME")

    def name = @env.fetch("GITHUB_REF_NAME")

    def tag? = @env.fetch("GITHUB_REF_TYPE") == "tag"

    def tag_refusal
      return if event == "push"

      "#{name} is released by a push of its tag, not by #{event}; push the tag, or rerun the run its push started"
    end

    def branch_refusal
      branch = name
      return if branch == "trunk" || RELEASE_BRANCH.match?(branch)

      "this workflow runs for trunk, a release/X.Y branch, or a tag, not for the branch #{branch}"
    end
  end
end
