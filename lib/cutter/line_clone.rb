# frozen_string_literal: true

require_relative "trunk_fixes"

module Cutter
  class LineClone
    def initialize(git, remote, changelog, pick)
      @git = git
      @remote = remote
      @changelog = changelog
      @pick = pick
    end

    def fixes(released)
      start
      # Only the commits of the release that the line lacks, which are trunk's
      # since the line began.
      @remote.fetch_lacking(@git, released)
      fixes = TrunkFixes.new(@git, @changelog, @git.run(listing).split)
      check_out(fixes.unfetched)
      fixes.to_a
    end

    def carry(fix) = @pick.problem(fix)

    def push = @remote.push(@git)

    def push_with(credentials) = @remote.push(@git, credentials)

    def tip = @git.run(%w[rev-parse HEAD]).strip

    def branch = @remote.branch

    def workflows_changed?(since) = !@git.try(["diff", "--quiet", since, "HEAD", "--", ".github/workflows"])[1]

    private

    def start
      @git.run(%w[init -q])
      # The checkout holds each file's bytes as the branch has them, whatever
      # the machine's git converts line endings to.
      @git.run(%w[config core.autocrlf false])
    end

    def listing = ["rev-list", "--reverse", "--topo-order", "--no-merges", "FETCH_HEAD", "--", @changelog]

    def check_out(parents)
      # The line's tip, and each parent whose changelog the comparison needs
      # and the fetch left out, since the line holds it.
      @remote.fetch(@git, *parents, depth: 1)
      @git.run(%w[checkout -q --force --detach FETCH_HEAD])
    end
  end
end
