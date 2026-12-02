# frozen_string_literal: true

module Cutter
  class StableBranch
    NAME = "stable"

    def initialize(github, tagged, tags)
      @github = github
      @tagged = tagged
      @tags = tags
      @branch = nil
    end

    def due?
      version = @tagged.version
      return false unless version && @tagged.tag.moves_stable?

      # A higher tag counts only once GitHub has its release: a tag whose run
      # stopped released nothing, so the highest release is still this one.
      @tags.above(version).none? { @github.release?(it.tag.to_s) }
    end

    def lags? = due? && branch.commit != commit

    def branch = @branch ||= @github.branch(NAME)

    def commit = @tagged.commit

    def to_s = "#{commit[0, 7]}, the commit of #{@tagged.tag}"
  end
end
