# frozen_string_literal: true

require_relative "issues/concern"

module Cutter
  module MainlineConcern
    # The key of the problem of a mainline branch that isn't there.
    KEY = "release mainline"
    TRIED = "Cutter looked for your mainline branch, the one it releases from and the build cop guards, by the name " \
            "that `trunk` in `.config/cutter.yml` gives, or by `trunk` when the file has no such key."
    TODO = "Give the branch's name as `trunk` in `.config/cutter.yml`, such as `trunk: main`, and push that to the " \
           "branch. Runs for release branches, and the build cop, read the name on the repository's default branch. " \
           "When that is the branch of your newest stable release, they have the name once the next stable release " \
           "is out, or as soon as you make the mainline branch the default. Until then, they release and revert " \
           "nothing. Once a run for the branch shows in its summary what it would release, or that it has nothing " \
           "to, Cutter has found the branch. Cutter closes this issue with the next release, and you may close it " \
           "before."

    def self.of(message)
      Issues::Concern.new(key: KEY, title: "Cutter can't find your mainline branch", happened: [message],
                          tried: TRIED, todo: TODO)
    end
  end
end
