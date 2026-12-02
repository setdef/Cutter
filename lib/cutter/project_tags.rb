# frozen_string_literal: true

require_relative "tagged"

module Cutter
  class ProjectTags
    def initialize(github, project)
      @github = github
      @project = project
    end

    def highest_first = @highest_first ||= by_version.sort_by(&:first).reverse.map(&:last)

    def elsewhere?(tag, commit) = highest_first.any? { it.version == tag.version && it.commit != commit }

    private

    def by_version
      @github.tags.filter_map do |name, commit|
        tagged = Tagged.new(@project.tag(name), commit)
        version = tagged.version
        [version, tagged] if version
      end
    end
  end
end
