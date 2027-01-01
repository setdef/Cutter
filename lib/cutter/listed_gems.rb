# frozen_string_literal: true

require "time"

module Cutter
  class ListedGems
    WITH_GEM = ->(release) { release.fetch("assets").any? { it.fetch("name").end_with?(".gem") } }

    def initialize(listed)
      @listed = listed
    end

    def since(time)
      releases = @listed.published.select(&WITH_GEM)
      published = releases.to_h { [it.fetch("tag_name"), Time.iso8601(it.fetch("published_at"))] }
      # The oldest first, which has waited the longest.
      published.select { |_tag, at| at > time }.sort_by(&:last).map(&:first)
    end
  end
end
