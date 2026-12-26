# frozen_string_literal: true

require_relative "build_cop/commit"
require_relative "build_cop/reverts"

module Cutter
  class LaterReverts
    class Clones
      def initialize(checkouts)
        @checkouts = checkouts
      end

      def of(branch) = @checkouts.call(branch)
    end

    def initialize(github, tip, checkouts)
      @github = github
      @tip = tip
      @reverts = BuildCop::Reverts.new(Clones.new(checkouts), tip.branch)
    end

    def find
      pairs = standing.lazy.flat_map { pairs_of(it) }
      # git is asked last, since each answer costs a fetch.
      pairs.find { |revert, commit| contained?(commit) && yield(commit.sha) && @reverts.of?(revert, commit) }
    end

    private

    def standing
      # Newest first: a revert counts for nothing once a later commit reverts
      # it, and counts again once that later commit is reverted too.
      @tip.later.reverse.each_with_object([]) do |commit, kept|
        kept << commit if kept.none? { @reverts.of?(it, commit) }
      end
    end

    def pairs_of(revert)
      revert.named.map { [revert, BuildCop::Commit.new(sha: it, message: "", parents: [])] }
    end

    def contained?(commit) = @github.contains?(@tip.commit, commit.sha)
  end
end
