# frozen_string_literal: true

require_relative "release_inputs"
require_relative "unbuilt_tag"
require_relative "version_record"
require_relative "version_writes"

module Cutter
  class RunBuild
    def initialize(env, github)
      @env = env
      @github = github
    end

    def writes(previews) = VersionWrites.needed(@env, @github, previews)

    def placed(preview) = preview.tagged.built_as(commit)

    def candidate(preview, tagged, share) = inputs(preview).release(tagged, share)

    def problem(tagged, _preview)
      VersionRecord.from(@env).built.problem(tagged.tag) || UnbuiltTag.new(tagged, commit).problem
    end

    private

    def commit = @env.fetch("GITHUB_SHA")

    # @dynamic env, github
    attr_reader :env, :github

    def inputs(preview) = ReleaseInputs.new(@env, @github, preview.project, preview.news)
  end
end
