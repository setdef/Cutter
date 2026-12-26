# frozen_string_literal: true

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
      branch = @env.fetch("GITHUB_REF_NAME")
      pushed(writes, VersionToken.new(@github, branch), @checkouts.call(branch))
    end

    private

    def pushed(writes, token, checkout)
      result = VersionChange.new(checkout, writes).tried(token)
      token.problem || VersionLanding.new(@github, VersionSaid.new(writes, @env)).hold(result, checkout, token)
    end
  end
end
