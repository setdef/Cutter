# frozen_string_literal: true

module Cutter
  class OnBranch
    def initialize(env, branch)
      @env = env
      @named = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => branch }
    end

    def fetch(name) = @named.fetch(name) { @env.fetch(name) }
  end
end
