# frozen_string_literal: true

require_relative "../issues/concern"
require_relative "../issues/literal"

module Cutter
  module BuildCop
    module Concerns
      # The key of the problem that stops every run of the build cop until
      # the caller's setup changes, and of the watch's.
      SETUP = "build-cop setup"
      WATCH = "build-cop watch"
      # The titles of those problems, whatever stops the run or the watch,
      # since a later run edits an issue's body and never its title.
      TITLE = "The build cop's setup stops every run"
      WATCH_TITLE = "The build cop's watch stops every run"
      REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/build-cop.md"

      def self.key(branch) = "build-cop #{branch}"

      def self.branch(name, lines)
        shown = Issues::Literal.new(name).span
        Issues::Concern.new(
          key: key(name), title: "The build cop can't put #{shown} right", happened: lines,
          tried: "The build cop judged the CI runs of #{shown}: it ran their failed jobs again where they could " \
                 "be flaky, and looked for the commit that broke #{shown} to revert it. What happened says where " \
                 "it stopped.",
          todo: "Put #{shown} right: fix or revert the commit in the lines under What happened, or put right what " \
                "GitHub refused, such as a branch rule that doesn't let `github-actions[bot]` push. The build cop " \
                "closes this issue once a run of it leaves nothing on #{shown} for a person."
        )
      end

      def self.setup(message)
        Issues::Concern.new(
          key: SETUP, title: TITLE, happened: [message],
          tried: "The build cop asked GitHub, through its API or through git, and GitHub refused, as it does every " \
                 "run until the setup changes, as [A 4xx answer that every run gets](#{REFERENCE}#a-4xx-answer-" \
                 "that-every-run-gets) lists.",
          todo: "Put right what the answer names: install the GitHub App on the repository, add `workflow_dispatch` " \
                "to the workflow, or grant the job that calls the build cop `actions: write` and `contents: " \
                "write`. The build cop closes this issue once a run of it gets past the requests every run makes."
        )
      end

      def self.watch(message)
        Issues::Concern.new(
          key: WATCH, title: WATCH_TITLE, happened: [message],
          tried: "The build cop's watch listed the CI runs that the build cop started, to start the build cop " \
                 "again when one ended, and GitHub refused, as it does every watch until the setup changes.",
          todo: "Put right what the answer names: add `workflow_dispatch:` to the `on:` of the workflow that calls " \
                "the build cop, grant its job `actions: write`, name a CI workflow that exists, or set `watch: " \
                "false`. The watch closes this issue once GitHub starts the build cop's workflow for it."
        )
      end
    end
  end
end
