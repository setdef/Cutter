# frozen_string_literal: true

require_relative "clear"
require_relative "verbatim"
require_relative "waiting"

module Cutter
  module BuildCop
    class Quiet
      UNREAD = "passed or failed among the runs the build cop read."
      NOTHING = "so there is nothing to do."

      def initialize(branch)
        @branch = branch
      end

      def unread = Waiting.new(@branch, "no CI run on #{shown} #{UNREAD}")

      def green(run) = Clear.new(@branch, "#{subject} is green: #{run} passed on #{run.commit[0, 7]}, #{NOTHING}")

      class PerPush < Quiet
        def unread
          # The CI workflow's runs say whether the branch is green.
          Clear.new(branch, "no per-push run on #{shown} #{UNREAD}")
        end

        private

        def subject = "the per-push workflow"
      end

      private

      # @dynamic branch
      attr_reader :branch

      def shown = Verbatim.new(@branch)

      def subject = shown.to_s
    end
  end
end
