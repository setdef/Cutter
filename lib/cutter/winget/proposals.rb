# frozen_string_literal: true

require_relative "authorized"
require_relative "community"
require_relative "fork"
require_relative "proposal"
require_relative "unlisted"

module Cutter
  module WinGet
    class Proposals
      def initialize(settings, connection, token, check)
        @settings = settings
        @connection = connection
        @token = token
        @check = check
      end

      def of(prefix)
        # Not every package of a repository has to be on WinGet, but a project
        # with the job wants one there.
        enrollment.none? ? Unlisted.new : all[prefix]
      end

      def all = enrollment.packages.transform_values { proposal(it) }

      private

      def enrollment = @enrollment ||= @settings.call

      def proposal(identifier)
        account = enrollment.account
        fork = Fork.new(@connection, account)
        Authorized.new(Proposal.new(identifier, Community.new(@connection), fork, @check), @token, account)
      end
    end
  end
end
