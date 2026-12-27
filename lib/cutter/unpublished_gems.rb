# frozen_string_literal: true

require_relative "issues/concern"
require_relative "unread_releases"

module Cutter
  module UnpublishedGems
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/rubygems.md"
    GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/how-to/push-gems.md"

    # What a person hears of an output that names no release Cutter can read.
    UNREAD = UnreadReleases.new("rubygems", "RubyGems.org", REFERENCE)

    def self.failure(release) = "Cutter can't publish #{release} to RubyGems.org"

    def self.concern(release, problems)
      Issues::Concern.new(
        key: release.key, title: "Cutter can't publish `#{release}` to RubyGems.org", happened: problems,
        tried: "Cutter tried to publish each gem of the release #{release} on GitHub to RubyGems.org, " \
               "with trusted publishing, as [the RubyGems.org workflow](#{REFERENCE}) says.",
        todo: "Put right what the lines under What happened say. [Push your gem to RubyGems.org](#{GUIDE}) has " \
              "the steps that set a gem up there. Then run the `rubygems` job of the run named below again. " \
              "RubyGems.org keeps each version it has, so a run again publishes only what it lacks. " \
              "Cutter closes this issue once RubyGems.org has every gem of #{release}."
      )
    end
  end
end
