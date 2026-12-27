# frozen_string_literal: true

require_relative "commit_tag"
require_relative "differing_workflows"
require_relative "no_untagged_release"
require_relative "run_branch"
require_relative "tag_maker"
require_relative "untagged_packages"
require_relative "untagged_release"

module Cutter
  class UntaggedReleases
    def initialize(env, github, branch_hold, build)
      @env = env
      @github = github
      @branch_hold = branch_hold
      @build = build
    end

    def of(previews, waiting)
      return NoUntaggedRelease.new unless @env.settings.release_without_tag?

      # A run for trunk previews each package of several, and releases each
      # one whose changelog calls for a version, but for those in `waiting`,
      # whose files don't state theirs.
      releases = (previews - waiting).select(&:releasable).map { release_of(it) }
      previews.one? ? releases.first || NoUntaggedRelease.new : UntaggedPackages.new(@env, @github, releases)
    end

    private

    def release_of(preview) = UntaggedRelease.new(@env, @github, @build, tagging(preview))

    def tagging(preview)
      tagged = @build.placed(preview)
      workflows = DifferingWorkflows.new(@github, tagged.commit, RunBranch.from(@env))
      maker = TagMaker.new(@github, tagged, workflows) { @branch_hold.of_release(preview.project, tagged.tag) }
      CommitTag.new(tagged, preview, maker)
    end
  end
end
