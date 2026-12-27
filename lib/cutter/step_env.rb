# frozen_string_literal: true

require_relative "missing_trunk"

module Cutter
  class StepEnv
    def initialize(env, settings)
      @env = env
      @settings = settings
    end

    # @dynamic settings
    attr_reader :settings

    def fetch(name) = @env.fetch(name)

    def tag? = fetch("GITHUB_REF_TYPE") == "tag"

    def trial? = fetch("GITHUB_REF_NAME").start_with?(MissingTrunk::TRIAL)

    def cuts?
      # A tag has its commit already, and a project that tags each release
      # itself has the version written on the branch first. A trial of the
      # build cop's releases nothing either way, and builds a version always.
      !tag? && (trial? || @settings.release_without_tag?)
    end

    def title
      given = @settings.title
      given.empty? ? fetch("GITHUB_REPOSITORY").split("/").last.to_s : given
    end
  end
end
