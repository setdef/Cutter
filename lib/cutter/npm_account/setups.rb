# frozen_string_literal: true

require_relative "first_versions"
require_relative "publishers"
require_relative "setup"
require_relative "trust_list"

module Cutter
  module NpmAccount
    class Setups
      def initialize(registry, account, builds)
        @registry = registry
        @account = account
        @builds = builds
      end

      def of(names, workflow)
        publishers = Publishers.new(@account, workflow, TrustList.new(@account, workflow.to_a, @registry))
        chosen = names.empty? ? @builds.names : names
        chosen.map { Setup.new(it, workflow, first(it), publishers) }
      end

      private

      def first(name)
        FirstVersions.new(@account, @registry, @builds) unless @registry.find(name, "latest").there?
      end
    end
  end
end
