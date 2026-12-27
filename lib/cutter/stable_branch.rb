# frozen_string_literal: true

require_relative "project_tags"

module Cutter
  class StableBranch
    def initialize(github, tagged, project)
      @github = github
      @tagged = tagged
      @tags = ProjectTags.new(github, project)
      @branch = nil
    end

    def due?
      version = @tagged.version
      return false unless version && @tagged.tag.moves_stable?

      !@tags.released_above?(version)
    end

    def lags? = due? && branch.commit != commit

    def released?
      # Cutter leaves the branch at a release's tag and nowhere else, so at
      # any other commit it is somebody else's.
      at = branch.commit
      !at || @tags.highest_first.any? { it.commit == at }
    end

    def branch = @branch ||= @github.branch(name)

    def name = @tagged.tag.branches.stable

    def commit = @tagged.commit

    def tag = @tagged.tag

    def to_s = "#{commit[0, 7]}, the commit of #{@tagged.tag}"
  end
end
