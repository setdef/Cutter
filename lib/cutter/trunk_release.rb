# frozen_string_literal: true

require_relative "project_tags"
require_relative "release_branch"

module Cutter
  class TrunkRelease
    def initialize(github, project)
      @github = github
      @project = project
    end

    def newest
      # The highest tag is trunk's, as a line releases patches below it, so
      # this usually asks about one tag.
      ProjectTags.new(@github, @project).highest_first.find do |tagged|
        @github.release?(tagged.tag.to_s) && @github.on_branch?(tagged.commit, ReleaseBranch::TRUNK)
      end
    end
  end
end
