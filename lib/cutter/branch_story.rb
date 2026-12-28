# frozen_string_literal: true

require_relative "branch_commits"
require_relative "branch_hold"
require_relative "branch_versions"
require_relative "caller_repository"
require_relative "hold"
require_relative "preview_inputs"

module Cutter
  class BranchStory
    # A run's look at the branch it is for: what Cutter did there before, and
    # what the branch's newest commit calls for.
    At = Data.define(:env, :commit)

    class At
      # @dynamic env, commit

      def fetch(name) = name == "GITHUB_SHA" ? commit : env.fetch(name)

      def settings = env.settings
    end

    def initialize(env, github)
      @env = env
      @github = github
    end

    # @dynamic env, github
    attr_reader :env, :github

    def run = "#{CallerRepository.url(@env)}/actions/runs/#{@env.fetch('GITHUB_RUN_ID')}"

    def branch = @env.fetch("GITHUB_REF_NAME")

    def previews(tip) = PreviewInputs.new(At.new(@env, tip), @github).previews

    def hold(tip) = BranchHold.new(self).at(tip)

    def made
      # What an earlier job of this run made, as the branch has it.
      tip = @github.branch(branch).commit
      BranchHold.new(self).again(versions(tip)) if tip
    end

    def taken_back(commit)
      tip = @github.branch(branch).commit.to_s
      return Hold.summary("#{branch} is gone, so this run releases nothing.") if tip.empty?

      revert = BranchCommits.new(@github.commits(commit, tip).reverse).standing.revert_of(commit)
      Hold.summary("#{revert.short} reverts Cutter's commit #{commit[0, 7]}, so this run releases nothing.") if revert
    end

    def versions(tip) = BranchVersions.new(@github, tip, run)
  end
end
