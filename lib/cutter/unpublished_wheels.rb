# frozen_string_literal: true

require_relative "issues/concern"
require_relative "unread_releases"

module Cutter
  module UnpublishedWheels
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/pypi.md"
    AGAIN = "Put right what the lines under What happened say, then run the `pypi` job of the run named below " \
            "again. It publishes only what PyPI lacks."
    LATE = "PyPI takes a version's files for 14 days after the first one. GitHub runs a run again for 30 days, and " \
           "keeps its artifact as long as your settings say. After that, close this issue: the next release " \
           "publishes a new version."
    SETUP = <<~TEXT.chomp
      When PyPI answered `invalid-publisher`, or said that the token isn't allowed to upload to the project, nobody has set the workflow up for that project. In a clone of the repository, run this first:

      ```sh
      cutter connect pypi
      ```
    TEXT

    def self.unread = UnreadReleases.new("pypi", "PyPI", REFERENCE)

    def self.failure(release) = "Cutter can't publish #{release} to PyPI"

    def self.concern(release, problems)
      Issues::Concern.new(
        key: release.key, title: "Cutter can't publish `#{release}` to PyPI", happened: problems,
        tried: "Cutter tried to publish each wheel of the release #{release}, from the artifact of the run that " \
               "released it, as [the PyPI action](#{REFERENCE}) says.",
        todo: [AGAIN, SETUP, "Cutter closes this issue once PyPI has every wheel of #{release}. #{LATE}"].join("\n\n")
      )
    end
  end
end
