# frozen_string_literal: true

require_relative "apart"

module Cutter
  module BuildCop
    class Overtaken < Apart
      def spent? = false

      def step(finding) = finding.repeat(self)

      def to_s = "#{passed} only after the failure"
    end
  end
end
