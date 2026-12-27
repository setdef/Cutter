# frozen_string_literal: true

require_relative "issues/concern"
require_relative "unread_releases"

module Cutter
  module UnproposedReleases
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/winget.md"

    def self.unread = UnreadReleases.new("winget", "WinGet", REFERENCE)

    def self.key(tag) = "winget #{tag}"

    def self.title(release) = "Cutter can't publish `#{release}` to WinGet"

    def self.failure(release) = "Cutter can't publish #{release} to WinGet"

    def self.concern(release, problems)
      Issues::Concern.new(
        key: release.key, title: title(release), happened: problems,
        tried: "Cutter tried to propose the release #{release} to Microsoft, whose repository WinGet installs from, " \
               "as [the WinGet workflow](#{REFERENCE}) says.",
        todo: "Put right what the lines under What happened say. Then run the `winget` job of the run named below " \
              "again, which GitHub allows for 30 days. A run again proposes only what Microsoft doesn't have yet. " \
              "After that, close this issue: the next release proposes a new version."
      )
    end

    def self.answered(tag, problems)
      Issues::Concern.new(
        key: key(tag), title: title(tag), happened: problems,
        tried: "Cutter proposed the release #{tag} to Microsoft, whose repository WinGet installs from. The build " \
               "cop's runs read what Microsoft answers, as [the WinGet workflow](#{REFERENCE}#what-microsoft-" \
               "answers) says, and this waits for a person.",
        todo: "Do what the lines under What happened say, on GitHub's page of the request, signed in as the account " \
              "that proposed it. For a request that Microsoft closed, run the `winget` job of the run that " \
              "published #{tag} again once nothing is in the way: it opens another. Cutter closes this issue once " \
              "WinGet has #{tag}, or a newer release has taken its place."
      )
    end
  end
end
