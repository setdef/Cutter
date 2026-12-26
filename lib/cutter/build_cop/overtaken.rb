# frozen_string_literal: true

require_relative "apart"
require_relative "tidied"

module Cutter
  module BuildCop
    class Overtaken < Apart
      def spent? = false

      def step(finding)
        # What the jobs did there stands, so the rest of the run shows nothing
        # more.
        Tidied.of(finding.repeat(self), before.surplus)
      end

      def to_s = "#{passed} only after the failure"
    end
  end
end
