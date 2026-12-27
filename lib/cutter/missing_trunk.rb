# frozen_string_literal: true

require_relative "hold"
require_relative "named_trunk"
require_relative "run_settings"

module Cutter
  class MissingTrunk
    # The build cop makes these branches, and looks for the mainline branch
    # itself.
    TRIAL = "bisect/"

    def initialize(env, name)
      @branch = env.fetch("GITHUB_REF_NAME")
      @env = env
      @name = name
    end

    def hold(github)
      return if @branch == @name || @branch.start_with?(TRIAL)

      missing = NamedTrunk.new(github, @name).missing("Cutter releases nothing")
      Hold.mainline("#{missing}#{where}") if missing
    end

    private

    def where
      return "" unless RunSettings::LINE.match?(@branch)

      "; a run for a release branch reads the name on the default branch, #{@env.fetch('CUTTER_DEFAULT_BRANCH')}"
    end
  end
end
