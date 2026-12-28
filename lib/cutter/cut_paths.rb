# frozen_string_literal: true

require_relative "branch_commit"

module Cutter
  class CutPaths
    def initialize(github, commit)
      @github = github
      @commit = commit
      @entries = nil
    end

    def mode(path) = entries.to_h.fetch(path).kind.fetch(0)

    def problem(paths) = paths.lazy.filter_map { fault(it) }.first

    private

    def fault(path)
      return "GitHub lists the tree of #{@commit[0, 7]} only in part" unless entries
      return "#{path} is a workflow file, which the run's token can't change" if BranchCommit::WORKFLOWS.match?(path)

      # The contents that GitHub gives for a symbolic link are those of the
      # file it leads to, which may be outside the repository.
      "#{path} is a symbolic link, or is in a folder that is one" unless entries.to_h[path]&.file?
    end

    def entries = (@entries ||= [@github.entries(@commit)]).first
  end
end
