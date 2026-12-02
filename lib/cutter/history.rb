# frozen_string_literal: true

require_relative "tagged"

module Cutter
  class History
    def initialize(github, commit, project)
      @github = github
      @commit = commit
      @project = project
      @ancestry = {}
    end

    def latest = earlier.first

    def latest_released
      # In an array, since nil is an answer to keep too.
      (@latest_released ||= [earlier.find { @github.release?(it.tag.to_s) }]).first
    end

    private

    def earlier
      # Lazy, highest version first, so that it asks whether a tag comes
      # before the commit only until it finds what it looks for.
      tagged.lazy.select { ancestor?(it.commit) }
    end

    def tagged = @tagged ||= by_version.sort_by(&:first).reverse.map(&:last)

    def by_version
      @github.tags.filter_map do |name, commit|
        tagged = Tagged.new(@project.tag(name), commit)
        version = tagged.version
        [version, tagged] if version
      end
    end

    def ancestor?(commit)
      # A tag on the commit itself, such as a tag pushed again with the
      # right version, comes before it in no history.
      commit != @commit && @ancestry.fetch(commit) { @ancestry[commit] = @github.ancestor?(commit, @commit) }
    end
  end
end
