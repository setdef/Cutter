# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Revert < Decision
      def initialize(failure, blame, clone)
        super(failure)
        @blame = blame
        @clone = clone
      end

      def action = "revert"

      def commit = @blame.commit.sha

      def summary
        said("#{failure.red_jobs.again}, and #{@blame}, so the build cop reverts it, pushes the revert to " \
             "#{failure.shown_branch}, and starts CI there.")
      end

      def take(hands) = hands.revert(@clone)

      class WithApp < Revert
        def initialize(failure, blame, clone, change)
          super(failure, blame, clone)
          @change = change
        end

        def summary
          said("#{failure.red_jobs.again}, and #{blame}, so the build cop reverts it and pushes the revert to " \
               "#{failure.shown_branch} with the GitHub App's token, since it #{@change.in_brief}. GitHub " \
               "starts CI there for the push.")
        end

        def take(hands) = hands.revert_with_app(clone)
      end

      private

      # @dynamic blame, clone
      attr_reader :blame, :clone
    end
  end
end
