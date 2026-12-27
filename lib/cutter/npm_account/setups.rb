# frozen_string_literal: true

require_relative "candidate"
require_relative "placeholders"
require_relative "publishers"
require_relative "setup"
require_relative "trust_list"

module Cutter
  module NpmAccount
    class Setups
      def initialize(registry, account)
        @registry = registry
        @account = account
      end

      def of(names, workflow)
        placeholders = Placeholders.new(@account, @registry, workflow.repository)
        publishers = Publishers.new(@account, workflow, TrustList.new(@account, workflow.to_a, @registry))
        candidates(names).map { Setup.new(it, workflow, placeholders, publishers) }
      end

      private

      def candidates(names) = names.map { Candidate.new(it, @registry.find(it, "latest").there?) }
    end
  end
end
