# frozen_string_literal: true

require_relative "build_cop/commit"
require_relative "fetch_answer"
require_relative "trunk_fixes"

module Cutter
  class LineClone
    def initialize(git, remote, changelog, pick)
      @git = git
      @remote = remote
      @changelog = changelog
      @pick = pick
    end

    def fixes(released) = FetchAnswer.guarding(branch) { lacking(released) }

    def carry(fix) = @pick.problem(fix)

    def push = @remote.push(@git)

    def push_with(credentials) = @remote.push(@git, credentials)

    def tip = @git.run(%w[rev-parse HEAD]).strip

    def branch = @remote.branch

    def workflows_changed?(since) = !@git.try(["diff", "--quiet", since, "HEAD", "--", ".github/workflows"])[1]

    private

    def lacking(released)
      start
      # Only the commits of the release that the line lacks, which are trunk's
      # since the line began.
      @remote.fetch_lacking(@git, released)
      # A fix that a later commit of those reverts is no fix the line lacks.
      fixes = TrunkFixes.new(@git, @changelog, @git.run(listing).split - reverted)
      check_out(released)
      fixes.to_a
    end

    def start
      @git.run(%w[init -q])
      # The checkout holds each file's bytes as the branch has them, whatever
      # the machine's git converts line endings to.
      @git.run(%w[config core.autocrlf false])
    end

    def reverted = @git.run(%w[log --format=%B FETCH_HEAD]).scan(BuildCop::Commit::REVERTED).flatten

    def listing = ["rev-list", "--reverse", "--topo-order", "--no-merges", "FETCH_HEAD", "--", @changelog]

    def check_out(released)
      # The parents of the oldest commits, which the line holds: their
      # changelogs are what those commits changed, and a cherry-pick of a
      # commit with no parent in the history would conflict in every file.
      @remote.deepen(@git, released)
      @remote.fetch(@git, depth: 1)
      @git.run(%w[checkout -q --force --detach FETCH_HEAD])
    end
  end
end
