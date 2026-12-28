# frozen_string_literal: true

require_relative "caller_repository"
require_relative "earlier_records"

module Cutter
  class BranchRecord
    def initialize(story, date)
      @github = story.github
      @branch = story.branch
      @url = CallerRepository.url(story.env)
      @date = date
    end

    def of(release)
      record = release.record(@github, @date, @url)
      # A branch cut from a tag of an earlier Cutter's lacks the headings of
      # the releases before.
      from_trunk?(release.tag) ? record : record.on_line(EarlierRecords.new(@github, release, @url))
    end

    private

    def from_trunk?(tag) = tag.branches.trunk == @branch
  end
end
