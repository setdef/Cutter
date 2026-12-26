# frozen_string_literal: true

require_relative "exact_versions"
require_relative "place_authors"
require_relative "version_authors"

module Cutter
  class VersionOwners
    def initialize(past, commit, target)
      @authors = VersionAuthors.new(past)
      @target = target
      @known = {}
      @history = ->(file, version) { PlaceAuthors.new(past, @authors, file).chosen(version, commit) }
    end

    def written(places, project)
      # A page may mention a version that nobody has written yet.
      written = ExactVersions.new(@authors.tags.filter_map { project.tag(it).version })
      places.select { written.include?(it.version) }
    end

    def persons(places, left)
      # A place left behind is a problem at any version, and another one only
      # above the version that the changelog calls for.
      doubtful, ahead = places.partition { left.include?(it.key) }
      [others(doubtful), others(ahead.select { it.above?(@target) })]
    end

    def cutters?(place)
      # Cutter goes back no lower than a version that a person wrote.
      version = place.version
      chosen(place.file, version.to_s).none? { it == version || it > @target }
    end

    private

    def others(places) = places.reject { cutters?(it) }

    def chosen(file, version)
      # Several places of one file have one history.
      @known[[*file.key, version]] ||= @history.call(file, version)
    end
  end
end
