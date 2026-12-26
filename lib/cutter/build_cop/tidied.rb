# frozen_string_literal: true

require_relative "bisected"
require_relative "../series"

module Cutter
  module BuildCop
    class Tidied < Bisected
      def self.of(decision, trials) = trials.empty? ? decision : new(decision, trials)

      def summary
        ended = self.ended
        return super if ended.empty?

        branches = Series.new(ended.map { it.branch.shown })
        "#{super} The build cop needs #{branches} no more: it deletes each, and stops its runs."
      end

      def acts? = decision.acts?
    end
  end
end
