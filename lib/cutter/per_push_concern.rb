# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"
require_relative "release_concerns"

module Cutter
  module PerPushConcern
    TRIED = "Cutter tried to start %<file>s on %<branch>s, beside your main workflow, and GitHub refused, as it does " \
            "in every run until the cause is gone. Without a run of it on Cutter's commit, the build cop can't " \
            "judge the next push by its one commit."
    TODO = "Give %<file>s a `workflow_dispatch` trigger on %<branch>s, or, when %<branch>s has no such file in " \
           "`.github/workflows/`, put the file name right under `per-push-workflow` in `.config/cutter.yml`, as " \
           "[The per-push workflow](#{ReleaseConcerns::REFERENCE}/build-cop.md#the-per-push-workflow) says. Cutter " \
           "closes this issue once it starts the workflow on %<branch>s. If you take `per-push-workflow` out of " \
           "`.config/cutter.yml`, or %<branch>s is a release branch that takes no more fixes, close this issue " \
           "yourself.".freeze

    def self.key(branch) = "release per-push #{branch}"

    def self.of(workflow, branch, message)
      shown = { file: Issues::Literal.new(workflow).span, branch: Issues::Literal.new(branch).span }
      Issues::Concern.new(
        key: key(branch), title: "Cutter can't start the per-push workflow on #{shown.fetch(:branch)}",
        happened: [message], tried: format(TRIED, shown), todo: format(TODO, shown)
      )
    end
  end
end
