# frozen_string_literal: true

require_relative "settings"

module Cutter
  class BranchTip
    def initialize(env, github)
      @env = env
      @github = github
      @sha = nil
    end

    def branch = @env.fetch("GITHUB_REF_NAME")

    def sha = @sha ||= @github.branch(branch).commit.to_s

    def commit = @env.fetch("GITHUB_SHA")

    def moved? = sha != commit

    def gone? = sha.empty?

    def later = @github.commits(commit, sha)

    def settings = Settings.from(@env, Settings.file(@env, @github, sha))

    def to_s = "#{sha[0, 7]}, the tip of #{branch}"
  end
end
