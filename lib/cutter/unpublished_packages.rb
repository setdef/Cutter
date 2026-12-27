# frozen_string_literal: true

require_relative "issues/concern"

module Cutter
  module UnpublishedPackages
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/npm.md"

    # The key of the issue of an output that names no release Cutter can read.
    UNREAD = "npm releases"

    def self.unread(problem)
      Issues::Concern.new(
        key: UNREAD, title: "Cutter can't tell which releases to publish to npm", happened: [problem],
        tried: "Cutter tried to read the `releases` input of [the npm workflow](#{REFERENCE}).",
        todo: "Give the input `${{ needs.release.outputs.releases }}`, from the job that calls Cutter's release " \
              "workflow. The next release closes this issue."
      )
    end

    def self.failure(release) = "Cutter can't publish #{release} to npm"

    def self.concern(release, problems)
      Issues::Concern.new(
        key: release.key, title: "Cutter can't publish `#{release}` to npm", happened: problems.map(&:to_s),
        tried: "Cutter tried to publish each npm package of the release #{release}, from the artifact of the run " \
               "that released it, as [the npm workflow](#{REFERENCE}) says.",
        todo: [*problems.map(&:remedy).uniq,
               "A run again publishes only what npm lacks, and closes this issue once npm has every package of " \
               "#{release}. GitHub runs a run again for 30 days, and keeps its artifact as long as your settings " \
               "say. After that, close this issue: the next release publishes a new version."].join("\n\n")
      )
    end
  end
end
