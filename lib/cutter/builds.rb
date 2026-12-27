# frozen_string_literal: true

require_relative "cut_build"
require_relative "run_build"
require_relative "version_record"

module Cutter
  module Builds
    def self.of(env, github)
      record = VersionRecord.from(env)
      return RunBuild.new(env, github) unless record.cut?

      CutBuild.new(env, github, record.cut || env.fetch("GITHUB_SHA"))
    end
  end
end
