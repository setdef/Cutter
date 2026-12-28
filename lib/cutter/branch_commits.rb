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

    def made_by(run) = find { it.released_tags && it.message.include?(run) }

    def revert_of(sha) = find { it.named.include?(sha) }

    def waiting(out) = flat_map { it.released_tags.to_a }.reject { out.key?(it) }

    def taken_back
      # The tags of Cutter's commit that the newest one reverts.
      newest, *before = @commits
      before.select { newest&.names?(it) }.filter_map(&:released_tags).first.to_a
    end
  end
end
