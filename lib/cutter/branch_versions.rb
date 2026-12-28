# frozen_string_literal: true

require_relative "own_commits"

module Cutter
  class BranchVersions
    def initialize(github, head, run = "")
      @own = OwnCommits.new(github, head)
      @run = run
    end

    # @dynamic own
    attr_reader :own

    def newest = unfinished || @own.newest_out

    def made = commits.standing.made_by(@run)

    def unfinished = commits.standing.find { it.released_tags && !@own.out?(it) }

    def unfinished_over(commit)
      made = unfinished
      made unless commits.take_while { it != made }.map(&:sha).include?(commit.sha)
    end

    def waiting = tags_of(unfinished)

    def undone
      # A version that is out stays out, whatever becomes of its commit.
      tags_of(commits.undone)
    end

    private

    def commits = @commits ||= @own.since(@run)

    def tags_of(commit) = commit ? @own.missing(commit) : []
  end
end
