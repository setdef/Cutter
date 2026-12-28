# frozen_string_literal: true

require_relative "on_branch"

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

    def on(branch) = StepEnv.new(OnBranch.new(@env, branch), @settings)
  end
end
