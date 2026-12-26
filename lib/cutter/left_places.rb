# frozen_string_literal: true

require_relative "exact_versions"
require_relative "higher_versions"
require_relative "stated_place"

module Cutter
  class LeftPlaces
    def initialize(files, news, target)
      @files = files
      @news = news
      @target = target
    end

    def to_a
      # Places that state a version above the release before, and that no run
      # would write.
      before = @news.previous&.version
      before ? beyond(HigherVersions.new(before)) : []
    end

    private

    def beyond(higher)
      kept = places(ExactVersions::NONE).map(&:key)
      places(higher).reject { kept.include?(it.key) || it.version == @target }
    end

    def places(also) = StatedPlace.in(@files.call(also).to_a)
  end
end
