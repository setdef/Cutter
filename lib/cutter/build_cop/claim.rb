# frozen_string_literal: true

require_relative "leftovers"
require_relative "../github/error"

module Cutter
  module BuildCop
    class Claim
      def initialize(guarded, github)
        @leftovers = Leftovers.new(guarded, github)
      end

      def on?(name)
        names.include?(name)
      rescue GitHub::Error
        # A try left too long goes on until a later run ends it, and one ended
        # too soon keeps a commit on the branch that needs it.
        true
      end

      private

      def names = @names ||= @leftovers.trials.map { it.branch.to_s }
    end
  end
end
