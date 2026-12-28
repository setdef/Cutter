# frozen_string_literal: true

module Cutter
  module BuildCop
    class Idle
      def summary = "With `revert: false`, the build cop changed nothing: each step below is what it would take."

      def rerun(_run) = nil

      def rerun_job(_job) = nil

      def revert(_clone) = nil

      def revert_with_app(_clone) = nil

      def bisect(_trial) = nil

      def start_ci(_branch) = nil

      def start_per_push(_branch) = nil

      def try(_trial) = nil

      def finish(_trials) = nil
    end
  end
end
