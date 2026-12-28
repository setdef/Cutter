# frozen_string_literal: true

module Cutter
  class BranchCommits
    include Enumerable

    def initialize(commits)
      # Newest first.
      @commits = commits
    end

    def each(&) = @commits.each(&)

    def standing
      # A commit that a later one takes back doesn't count, unless a still
      # later one takes that back too.
      # @type var kept: Array[BuildCop::Commit]
      kept = []
      each { |commit| kept.push(commit) if kept.none? { it.names?(commit) } }
      BranchCommits.new(kept)
    end

    def made_by(run) = find { it.released_tags && it.maker == run }

    def revert_in(later) = later.find { |commit| any? { commit.names?(it) } }

    def newest?(sha) = @commits.first&.sha == sha

    def revert_of(sha) = find { it.named.include?(sha) }

    def undone
      # Cutter's commit that the newest one reverts. What came between the two
      # is a reason to make the version again.
      before = @commits[1]
      before if before&.released_tags && @commits.first.names?(before)
    end
  end
end
