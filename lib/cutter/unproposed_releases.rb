# frozen_string_literal: true

require_relative "issues/concern"
require_relative "unread_releases"

module Cutter
  module UnproposedReleases
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/winget.md"

    def self.unread = UnreadReleases.new("winget", "WinGet", REFERENCE)

    def self.failure(release) = "Cutter can't publish #{release} to WinGet"

    def self.concern(release, problems)
      Issues::Concern.new(
        key: release.key, title: "Cutter can't publish `#{release}` to WinGet", happened: problems,
        tried: "Cutter tried to propose the release #{release} to Microsoft, whose repository WinGet installs from, " \
               "as [the WinGet workflow](#{REFERENCE}) says.",
        todo: "Put right what the lines under What happened say. Then run the `winget` job of the run named below " \
              "again, which GitHub allows for 30 days. A run again proposes only what Microsoft doesn't have yet. " \
              "After that, close this issue: the next release proposes a new version."
      )
    end
  end
end
