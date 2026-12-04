# frozen_string_literal: true

require_relative "new_changes"
require_relative "release_branch"
require_relative "stable_branch"

module Cutter
  class ProjectRelease
    def initialize(project, tagged)
      @project = project
      @tagged = tagged
    end

    # @dynamic project, tagged
    attr_reader :project, :tagged

    def tag = @tagged.tag

    def branch(github) = ReleaseBranch.new(github, tag, @tagged.commit)

    def news(github) = NewChanges.at(github, @project, @tagged.commit)

    def stable(github) = StableBranch.new(github, @tagged, @project)
  end
end
