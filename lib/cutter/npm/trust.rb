# frozen_string_literal: true

require_relative "untrusted"

module Cutter
  module Npm
    class Trust
      def initialize(id_token, registry, step, caller)
        @id_token = id_token
        @registry = registry
        @step = step
        @caller = caller
      end

      def problems(packages)
        return [] if packages.empty?

        # One token of GitHub's serves every package of the run.
        id_token = masked(@id_token.for("npm:#{@registry.host}"))
        Untrusted.of(packages.map(&:name).reject { given?(it, id_token) }, @caller)
      end

      private

      def given?(name, id_token)
        @registry.token(name, id_token) { masked(it) }
      end

      def masked(secret)
        @step.mask(secret)
        secret
      end
    end
  end
end
