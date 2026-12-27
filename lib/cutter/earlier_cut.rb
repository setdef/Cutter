# frozen_string_literal: true

module Cutter
  class EarlierCut
    def initialize(github, base, candidates)
      @github = github
      @base = base
      @candidates = candidates
    end

    def commit(free)
      # A release whose tag is out is finished from the commit of its tag.
      tagged_by(free) || [tagged_by(@candidates)].compact.find { states?(it, free) }
    end

    def with(free)
      # Each package that is out has to state its version in the commit that
      # the others get.
      @candidates.select { free.include?(it) || tagged?(it) }
    end

    private

    def tagged_by(candidates) = candidates.find { tagged?(it) }&.tagged&.commit

    def tagged?(candidate) = candidate.tagged.commit != @base

    def states?(commit, free)
      (free.select(&:behind?).map { it.tag.to_s } - @github.commit(commit).cutter.tags).empty?
    end
  end
end
