# frozen_string_literal: true

module Cutter
  module BuildCop
    class Idle
      def summary = "With `revert: false`, the build cop changed nothing: each step below is what it would take."

      def rerun(_run) = nil

      def revert(_clone) = nil
    end
  end
end
