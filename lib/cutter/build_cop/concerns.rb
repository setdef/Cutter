# frozen_string_literal: true

require_relative "../issues/concern"
require_relative "../issues/literal"

module Cutter
  module BuildCop
    module Concerns
      # The key of the problem that stops every run of the build cop until
      # the caller's setup changes, and the title of its issue, whatever
      # stops the run: a later run edits an issue's body and never its title.
      SETUP = "build-cop setup"
      TITLE = "The build cop's setup stops every run"
      REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/build-cop.md"
      LISTED = "[When a run fails](#{REFERENCE}#when-a-run-fails) lists".freeze

      def self.key(branch) = "build-cop #{branch}"

      def self.branch(name, lines)
        shown = Issues::Literal.new(name).span
        Issues::Concern.new(
          key: key(name), title: "The build cop can't put #{shown} right", happened: lines,
          tried: "The build cop judged the CI runs of #{shown}: it ran their failed jobs again where they could " \
                 "be flaky, and looked for the commit that broke #{shown} to revert it. What happened says where " \
                 "it stopped.",
          todo: put_right(shown)
        )
      end

      def self.put_right(shown)
        "Put #{shown} right: fix or revert the commit in the lines under What happened, or put right what " \
          "GitHub refused, such as a branch rule that doesn't let `github-actions[bot]` push. When the lines " \
          "say that the failure isn't the commit's, reverting it doesn't help: put right what the failed jobs " \
          "met outside it, such as a dependency's advisory, or, while the build cop looks again by itself, " \
          "wait for the failure to end. The build cop closes this issue once #{shown} is green or holds a " \
          "revert of the commit that broke it."
      end

      def self.refused(message)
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

      def self.stopped(message)
        Issues::Concern.new(
          key: SETUP, title: TITLE, happened: [message],
          tried: "The build cop checked its setup before it took a step, and found the problem that " \
                 "What happened gives. It stops every run the same way until the setup changes, as #{LISTED}.",
          todo: "Put right what the message names: give the `app-id` input together with the `app-private-key` " \
                "secret, or neither, with the whole RSA private key in PEM form as the secret; set the `days` input " \
                "to a number above 0 and at most 400; put right `.config/cutter.yml`, at the key the message " \
                "gives; or run the build cop on a runner whose git is 2.40 or later. " \
                "The build cop closes this issue once a run of it gets past the stop."
        )
      end
    end
  end
end
