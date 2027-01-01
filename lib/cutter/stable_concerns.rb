# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"
require_relative "release_concerns"

module Cutter
  module StableConcerns
    # The key of the problem of the branch for the newest stable release.
    KEY = "release stable"

    # What a person does about a branch that stays behind, with its name at
    # `%1$s`.
    UNSTICK = "Give Cutter [a GitHub App](#{ReleaseConcerns::REFERENCE}/github-app.md), let it past the rule that " \
              "refused the push, or move %1$s yourself. Then run the `release` job of the run named below again, or " \
              "let your next release move %1$s. A job run again keeps the workflow file of its commit, so a GitHub " \
              "App that you add counts from your next release. Cutter closes this issue once a run of the `release` " \
              "job finds %1$s at your highest release.".freeze

    def self.behind(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: KEY, title: "Cutter can't move #{shown}", happened: [message],
        tried: "Cutter published your highest release, and then tried to move #{shown} to it, as " \
               "[`stable`](#{ReleaseConcerns::REFERENCE}/release.md#stable) says.",
        todo: format(UNSTICK, shown)
      )
    end
  end
end
