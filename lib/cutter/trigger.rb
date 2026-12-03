# frozen_string_literal: true

require_relative "series"
require_relative "version"

module Cutter
  class Trigger
    # The events whose runs Cutter looks at.
    EVENTS = %w[push workflow_dispatch].freeze

    def initialize(env, packages)
      @env = env
      @packages = packages
    end

    def refusal
      return "this workflow runs for a branch or a tag, not for #{event}" unless EVENTS.include?(event)

      (tag_refusal if tag?) || @packages.problem
    end

    def notice
      return if tag? || accepted?(name)

      "Cutter previews nothing for the branch #{name}, since it previews only #{previews}."
    end

    private

    def event = @env.fetch("GITHUB_EVENT_NAME")

    def name = @env.fetch("GITHUB_REF_NAME")

    def tag? = @env.fetch("GITHUB_REF_TYPE") == "tag"

    def tag_refusal
      return if event == "push"

      "#{name} is released by a push of its tag, not by #{event}; push the tag, or rerun the run its push started"
    end

    def accepted?(branch)
      branch == "trunk" || Version::RELEASE_BRANCH.match?(branch) || @packages.of_branch(branch).any?
    end

    def previews = Series.new(["trunk", "a release/X.Y branch", *@packages.release_branches], "or")
  end
end
