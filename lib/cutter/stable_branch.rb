# frozen_string_literal: true

require_relative "project_tags"

module Cutter
  class StableBranch
    NAME = "stable"

    def initialize(github, tagged, project)
      @github = github
      @tagged = tagged
      @tags = ProjectTags.new(github, project)
      @branch = nil
    end

    def due?
      version = @tagged.version
      return false unless version && @tagged.tag.moves_stable?

      # A higher tag counts only once GitHub has its release: a tag whose run
      # stopped released nothing, so the highest release is still this one.
      # A pre-release never moves stable, so it never holds stable back.
      @tags.above(version).map(&:tag).reject(&:prerelease?).none? { @github.release?(it.to_s) }
    end

    def lags? = due? && branch.commit != commit

    def branch = @branch ||= @github.branch(NAME)

    def commit = @tagged.commit

    def to_s = "#{commit[0, 7]}, the commit of #{@tagged.tag}"
  end
end
