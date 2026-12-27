# frozen_string_literal: true

module Cutter
  module Npm
    class Caller
      def self.from(env)
        # acme/invoice/.github/workflows/ci.yml@refs/heads/trunk
        file = env.fetch("GITHUB_WORKFLOW_REF").split("@").fetch(0)
        new(env.fetch("GITHUB_REPOSITORY"), File.basename(file))
      end

      def initialize(repository, workflow)
        @repository = repository
        @workflow = workflow
      end

      def to_s = "#{@workflow} of #{@repository}"
    end
  end
end
