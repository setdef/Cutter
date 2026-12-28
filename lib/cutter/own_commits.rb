# frozen_string_literal: true

require_relative "branch_commits"

module Cutter
  class OwnCommits
    def initialize(github, head)
      @github = github
      @head = head
    end

    def missing(commit) = commit.released_tags.to_a.reject { tags.key?(it) }

    def out?(commit) = missing(commit).empty?

    def newest_out = commits.first(1).find { out?(it) }

    def revert_among(later) = commits.revert_in(later)

    def since(run)
      BranchCommits.new(oldest(run).flat_map { [*@github.commits(it.sha, @head).reverse, it] })
    end

    private

    def oldest(run)
      # Cutter makes a version only once the one before is out or taken back, so
      # nothing before the last version that is out waits, or before the one that
      # the run made, which may be out by now.
      [*commits.take_while { !out?(it) }, commits.made_by(run)].compact.last(1)
    end

    def commits = @commits ||= BranchCommits.new(@github.own_commits(@head).select(&:released_tags))

    def tags = @tags ||= @github.tags
  end
end
