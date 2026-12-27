# frozen_string_literal: true

require_relative "cut_build"
require_relative "own_cut"
require_relative "run_build"
require_relative "version_record"

module Cutter
  class Builds
    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @branch_hold = branch_hold
    end

    def of(previews) = (cut(previews) unless settings.tag_tested_commits_only?) || RunBuild.new(@env, @github)

    private

    def cut(previews)
      record = VersionRecord.from(@env)
      return CutBuild.new(@env, @github, record.cut || @env.fetch("GITHUB_SHA")) if record.cut?

      OwnCut.new(@env, @github, @branch_hold).build(previews) if own?(record)
    end

    def own?(record)
      # Without files to publish, no job had to build the commit that states
      # the version. A run with no record is of a project that releases by the
      # tags that people push, and goes on so.
      record.exist? && settings.release_without_tag? && @env.fetch("CUTTER_ARTIFACT").empty?
    end

    def settings = @env.settings
  end
end
