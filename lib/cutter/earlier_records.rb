# frozen_string_literal: true

module Cutter
  class EarlierRecords
    def initialize(github, release, repository_url)
      @github = github
      @release = release
      @url = repository_url
    end

    def missing_from(changelog) = before(@release, changelog)

    private

    def before(release, changelog)
      earlier = release.before(@github)
      return [] if !earlier || earlier.listed_in?(changelog)

      # A changelog that lists nothing for a release, or that Cutter can't
      # read, is from before the project kept it in Cutter's format, and so is
      # every one before it.
      record = record(earlier)
      record ? [record, *before(earlier, changelog)] : []
    end

    def record(release)
      date = @github.published_at(release.tag.to_s)
      release.record(@github, date, @url) unless release.news(@github).problem || !date
    end
  end
end
