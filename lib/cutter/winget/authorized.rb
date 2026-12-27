# frozen_string_literal: true

module Cutter
  module WinGet
    class Authorized
      def initialize(proposal, token, account)
        @proposal = proposal
        @token = token
        @account = account
      end

      def make(candidate)
        @token.check(@account)
        @proposal.make(candidate)
      end

      def show(candidate) = @proposal.show(candidate)
    end
  end
end
