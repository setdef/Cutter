# frozen_string_literal: true

require_relative "issues/concern"
require_relative "release_concerns"

module Cutter
  module MainlineConcern
    # The key of the problem of a main branch that isn't there.
    KEY = "release mainline"
    TRIED = "Cutter looked for the branch that everyone commits to, by the name that `trunk` in `.config/cutter.yml` " \
            "gives, or by `trunk` when the file doesn't give one."
    TODO = "Give the branch's name as [`trunk`](#{ReleaseConcerns::REFERENCE}/settings.md#trunk) in " \
           "`.config/cutter.yml`, and push that to the branch. Until then, Cutter releases and reverts nothing. Runs " \
           "for release branches, and the build cop, read the name on your default branch. When that is `stable`, " \
           "make the main branch the default until your next release, as [Rename trunk]" \
           "(https://github.com/setdef/Cutter/blob/trunk/docs/how-to/rename-a-branch.md#rename-trunk) shows. Close " \
           "this issue once a run for the branch says what it released, or that it has nothing to release.".freeze

    def self.of(message)
      Issues::Concern.new(key: KEY, title: "Cutter can't find your main branch", happened: [message],
                          tried: TRIED, todo: TODO)
    end
  end
end
