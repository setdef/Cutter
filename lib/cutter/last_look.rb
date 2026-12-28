# frozen_string_literal: true

require_relative "branch_commits"
require_relative "hold"

module Cutter
  class LastLook
    IDLE = "%s, so this run releases nothing."

    def initialize(github, branch, contents)
      @github = github
      @branch = branch
      @contents = contents
    end

    def hold
      # Once a tag is out, people may have the version, so its release goes on.
      return if @contents.tagged?

      reason = reason(@github.branch(@branch).commit.to_s)
      Hold.summary(format(IDLE, reason)) if reason
    end

    private

    def reason(tip) = tip.empty? ? "#{@branch} is gone" : reverted(later(tip))

    def later(tip) = BranchCommits.new(@github.commits(@contents.commit, tip).reverse).standing

    def reverted(later)
      later.each do |revert|
        sha = revert.named.find { @contents.include?(it) }
        return "#{revert.short} reverts #{@contents.shown(sha)}" if sha
      end
      nil
    end
  end
end
