# frozen_string_literal: true

require_relative "tagged"

module Cutter
  class ProjectTags
    def initialize(github, project)
      @github = github
      @project = project
    end

    def highest_first = sorted.map(&:last)

    def above(version) = sorted.take_while { it.first > version }.map(&:last)

    def below(version) = sorted.drop_while { it.first >= version }.map(&:last)

    def released_above?(version)
      # A higher tag counts only once GitHub has its release: a tag whose run
      # stopped released nothing.
      above(version).any? { it.fully_released?(@github) }
    end

    def elsewhere?(tag, commit) = highest_first.any? { it.version == tag.version && it.commit != commit }

    private

    def sorted = @sorted ||= by_version.sort_by(&:first).reverse

    def by_version
      @github.tags.filter_map do |name, commit|
        tagged = Tagged.new(@project.tag(name), commit)
        version = tagged.version
        [version, tagged] if version
      end
    end
  end
end
