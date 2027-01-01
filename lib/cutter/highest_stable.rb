# frozen_string_literal: true

require_relative "full_tags"
require_relative "stable_branch"

module Cutter
  class HighestStable < StableBranch
    def self.of(github, tag_source, project)
      # Below 1.0.0 this asks GitHub about no release.
      stable = FullTags.new(tag_source, project).highest_first.take_while { it.tag.moves_stable? }
      release = stable.find { it.published?(tag_source) }
      new(github, release, project) if release
    end

    def due? = true
  end
end
