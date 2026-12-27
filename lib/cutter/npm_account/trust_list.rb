# frozen_string_literal: true

require_relative "../patience"
require_relative "own_publishers"

module Cutter
  module NpmAccount
    class TrustList
      # How often, and how long apart in seconds, Cutter asks again for a
      # package that npm has only just taken.
      LOOKS = 12
      PAUSE = 5

      def initialize(account, claims, registry, patience: Patience.new(LOOKS, PAUSE))
        @account = account
        @claims = claims
        @registry = registry
        @patience = patience
      end

      def read(package)
        OwnPublishers.new(@patience.seek { found(package) } || listed(package), @claims)
      end

      def kept?(package, own) = own.kept?(@registry.publishers(package))

      private

      def found(package) = listed(package).then { |reply| reply unless reply.missing? }

      def listed(package) = @account.ask("trust", "list", package)
    end
  end
end
