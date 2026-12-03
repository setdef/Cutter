# frozen_string_literal: true

require "English"
require_relative "../fetch_answer"
require_relative "../git"

module Cutter
  module BuildCop
    class Fetch
      def initialize(checkout)
        @checkout = checkout
      end

      def call(*commits)
        # A revert needs each commit with its parent, which the branch's tip
        # may be far ahead of.
        @checkout.fetch(*commits, depth: 2)
      rescue GitFailure
        denial = FetchAnswer.after($ERROR_INFO, @checkout.branch).denied
        denial ? raise(FetchDenied, denial) : raise
      end
    end
  end
end
