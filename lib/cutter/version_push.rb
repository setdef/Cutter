# frozen_string_literal: true

require_relative "run_branch"
require_relative "version_change"
require_relative "version_landing"
require_relative "version_said"
require_relative "version_token"

module Cutter
  class VersionPush
    def initialize(env, github, checkouts)
      @env = env
      @github = github
      @checkouts = checkouts
    end

    def hold(writes)
      token = VersionToken.new(@github, RunBranch.from(@env))
      token.problem || tried(writes, token, @checkouts.call(@env.fetch("GITHUB_REF_NAME")))
    end

    private

    def tried(writes, token, checkout)
      result = VersionChange.new(checkout, writes).tried(token.push)
      VersionLanding.new(@github, VersionSaid.new(writes, @env)).hold(result, checkout, token)
    end
  end
end
