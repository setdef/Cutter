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

    def branch = @branch ||= @github.branch(name)

    def name = @tagged.tag.branches.stable

    def commit = @tagged.commit

    def to_s = "#{commit[0, 7]}, the commit of #{@tagged.tag}"
  end
end
