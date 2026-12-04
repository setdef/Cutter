# frozen_string_literal: true

module Cutter
  class StepEnv
    def initialize(env, settings)
      @env = env
      @settings = settings
    end

    # @dynamic settings
    attr_reader :settings

    def fetch(name) = @env.fetch(name)

    def title
      given = @settings.title
      given.empty? ? fetch("GITHUB_REPOSITORY").split("/").last.to_s : given
    end
  end
end
