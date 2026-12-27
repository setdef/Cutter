# frozen_string_literal: true

require "English"
require_relative "cut_versions"
require_relative "git"
require_relative "input_settings"
require_relative "run_cut"
require_relative "version_command"

module Cutter
  class CutCommand < VersionCommand
    def initialize(env, out, checkouts)
      # The job gives none of the release workflow's inputs, which are
      # deprecated, so they read as their defaults.
      super(InputSettings::DEFAULTS.merge(env.to_h), out)
      @checkouts = checkouts
    end

    def run(github)
      super
    rescue GitFailure
      unread($ERROR_INFO.to_s)
    end

    private

    def write(env, github)
      # A tag has its commit already, and a project that tags each release
      # itself has the version written on the branch first.
      whole = env.fetch("GITHUB_REF_TYPE") == "tag" || !env.settings.release_without_tag?
      whole ? built_whole(env, github) : cut(RunCut.of(env, github, @checkouts), VersionRecord.from(env))
      0
    end

    def built_whole(env, github)
      tags = VersionNames.new(env, step).tags(github)
      VersionRecord.from(env).write(tags)
      step.output(commit:) if tags.any?
    end

    def cut(run, record)
      candidates = run.candidates(step)
      made = run.commit(candidates)
      record.write_cut(CutVersions.new(step, commit).tell(made, candidates.map(&:tag)), made)
    end

    def unread(why)
      VersionRecord.unread(env).write_cut(build.lost(why), nil)
      0
    end
  end
end
