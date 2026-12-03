# frozen_string_literal: true

require_relative "carried_commit"

module Cutter
  class CherryPick
    def initialize(git, commit, changelog)
      @git = git
      @commit = commit
      @changelog = changelog
    end

    def problem(fix)
      # A fix that isn't carried leaves the checkout as the line's tip, for
      # the next fix.
      judged(fix)&.tap { @git.run(%w[reset -q --hard HEAD]) }
    end

    private

    def judged(fix)
      others = conflicts(fix) - [@changelog]
      others.empty? ? @commit.problem(fix) : "its cherry-pick conflicts in #{others.join(', ')}"
    end

    def conflicts(fix)
      _, picked, = @git.try(["cherry-pick", "-x", "--no-commit", fix.sha])
      unmerged = @git.run(%w[diff --name-only -z --diff-filter=U]).split("\0")
      raise GitFailure, "git cherry-pick failed" unless picked || unmerged.any?

      unmerged
    end
  end
end
