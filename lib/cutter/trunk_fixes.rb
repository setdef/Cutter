# frozen_string_literal: true

require_relative "changelog"
require_relative "fix"

module Cutter
  class TrunkFixes
    # The first parent a commit object names, which a shallow fetch keeps
    # even when it leaves the parent out.
    PARENT = /^parent (\h+)$/

    def initialize(git, changelog, commits)
      @git = git
      @changelog = changelog
      @commits = commits
      @parents = nil
    end

    def unfetched = parents.values.flatten.uniq.reject { fetched?(it) }

    def to_a = @commits.filter_map { fix(it) }

    private

    def parents = @parents ||= @commits.to_h { [it, first_parent(it)] }

    def first_parent(commit) = @git.run(["cat-file", "commit", commit]).scan(PARENT).flatten.first(1)

    def fetched?(commit) = @git.try(["cat-file", "-e", "#{commit}^{commit}"])[1]

    def fix(commit)
      added = changes([commit]).since(changes(parents.fetch(commit)))
      Fix.new(commit, added) if added.fix?
    end

    def changes(commits)
      # A commit with no changelog lists nothing, and so does the parent of
      # a commit that has none.
      Changelog.new(commits.map { @git.try(["show", "#{it}:#{@changelog}"]).first }.join.scrub).changes
    end
  end
end
