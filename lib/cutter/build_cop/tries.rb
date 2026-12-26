# frozen_string_literal: true

module Cutter
  module BuildCop
    class Tries
      def initialize(runs, label)
        @runs = runs
        @label = label
      end

      def none? = @runs.empty?

      def going? = going.any?

      def running = going.first&.latest(@label)

      def settled(github)
        going? ? nil : @runs.lazy.map { it.settled(github, @label) }.find(&:counted?)
      end

      def cancel(github) = going.each { github.cancel_run(it.id) }

      private

      def going = @runs.reject(&:ended?)
    end
  end
end
