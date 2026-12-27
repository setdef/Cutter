# frozen_string_literal: true

require_relative "project_release"
require_relative "tagged"

module Cutter
  class RecordedRelease
    # A run for a tag records its tag, and a run for a branch the release
    # that its release step found unfinished.
    TAG_RUN = %w[GITHUB_REF_NAME GITHUB_SHA].freeze
    BRANCH_RUN = %w[CUTTER_RECORD_TAG CUTTER_RECORD_COMMIT].freeze

    def self.each(env)
      # A run for a branch that released several packages hands every tag to
      # the record step, which records each release on its own.
      return [env] if env.fetch("GITHUB_REF_TYPE") == "tag"

      # Each release's tag is in the place of its commit.
      env.values_at(*BRANCH_RUN).map { it.to_s.split }.transpose.map { env.merge(BRANCH_RUN.zip(it).to_h) }
    end

    def initialize(env)
      @env = env
    end

    def name = named.first

    def commit = named.last

    def of(packages)
      project = packages.of_tag(name)
      ProjectRelease.new(project, Tagged.new(project.tag(name), commit))
    end

    private

    def named = (@env.fetch("GITHUB_REF_TYPE") == "tag" ? TAG_RUN : BRANCH_RUN).map { @env.fetch(it) }
  end
end
