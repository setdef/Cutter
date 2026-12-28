# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"
require_relative "release_concerns"

module Cutter
  module StableConcerns
    # The key of the problem of the branch for the newest stable release.
    KEY = "release stable"

    def self.behind(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: KEY, title: "Cutter can't move #{shown}", happened: [message],
        tried: "Cutter published your highest release, and then tried to move #{shown} to it, as " \
               "[`stable`](#{ReleaseConcerns::REFERENCE}/release.md#stable) says.",
        todo: "Give Cutter [a GitHub App](#{ReleaseConcerns::REFERENCE}/github-app.md), let it past the rule that " \
              "refused the push, or move #{shown} yourself. Cutter closes this issue once #{shown} is at your " \
              "highest release."
      )
    end
  end
end
