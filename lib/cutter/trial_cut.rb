# frozen_string_literal: true

require_relative "changelog_calls"
require_relative "cut_candidate"
require_relative "new_changes"
require_relative "new_cut"
require_relative "unmade_tag"
require_relative "version"

module Cutter
  class TrialCut
    def initialize(env, github)
      @github = github
      @commit = env.fetch("GITHUB_SHA")
      @packages = env.settings.packages
      @cut = NewCut.new(github, @commit, @packages)
    end

    def candidates(_step)
      # Nothing is released from a trial, so nothing but a file that can't be
      # written keeps a version from it.
      @packages.to_a.map { candidate(it) }.reject { it.blocked(@cut.paths) }
    end

    def commit(candidates) = @cut.of(candidates)

    def self.version(news)
      # A build that a higher version breaks has to break here too, whether or
      # not this commit has something to release.
      news.problem ? news.previous&.version&.next_patch || Version::FIRST : ChangelogCalls.of(news).version
    end

    private

    def candidate(project)
      news = NewChanges.at(@github, project, @commit)
      CutCandidate.new(@github, project, news, UnmadeTag.new(project.tag_of(TrialCut.version(news)), @commit))
    end
  end
end
