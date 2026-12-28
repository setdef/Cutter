# frozen_string_literal: true

require_relative "branch_commits"
require_relative "caller_repository"
require_relative "caller_workflow"
require_relative "hold"
require_relative "prepared"
require_relative "preview_inputs"
require_relative "red_branch"

module Cutter
  class BranchStory
    # A run's look at the branch it is for: what Cutter did there before, and
    # what the branch's newest commit calls for.
    PENDING = "%s isn't out yet, and Cutter releases one version at a time. Once it is out, or taken back, Cutter " \
              "starts a run for what came since."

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

    def hold(tip)
      recent = BranchCommits.new(@github.recent_commits(tip))
      commits = recent.standing
      again(commits) || undone(recent) || pending(commits) || red
    end

    def taken_back(commit)
      tip = @github.branch(branch).commit.to_s
      return Hold.summary("#{branch} is gone, so this run releases nothing.") if tip.empty?

      revert = BranchCommits.new(@github.commits(commit, tip).reverse).standing.revert_of(commit)
      Hold.summary("#{revert.short} reverts Cutter's commit #{commit[0, 7]}, so this run releases nothing.") if revert
    end

    private

    def again(commits)
      # The run made its commit in an earlier try.
      made = commits.made_by(run)
      Prepared.new(made.sha, tags_of(made), branch) if made
    end

    def undone(commits)
      taken = commits.taken_back
      # A version that is out stays out, whatever becomes of its commit.
      return if (taken - @github.tags.keys).empty?

      Hold.summary("Cutter took #{taken.join(', ')} back, and nobody has pushed since, so this run releases nothing. " \
                   "The next push to #{branch} starts it again.")
    end

    def pending(commits)
      waiting = commits.waiting(@github.tags)
      Hold.summary(format(PENDING, waiting.join(", "))) if waiting.any?
    end

    def red
      RedBranch.new(branch) if @github.verdict_on(CallerWorkflow.file(@env), branch) == :failed
    end

    def tags_of(commit)
      commit.released_tags.to_a.map { |name| env.settings.packages.of_tag(name).tag(name) }
    end
  end
end
