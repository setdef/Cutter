# frozen_string_literal: true

require_relative "reruns"
require_relative "shown"
require_relative "unshown"

module Cutter
  module BuildCop
    class Tries
      def initialize(runs, label)
        @runs = runs
        @label = label
      end

      def since(time) = Tries.new(@runs.select { it.created >= time }, @label)

      def going? = going.any?

      def spent?
        # Each run that GitHub canceled shows as little as a canceled attempt.
        @runs.count { !it.counted? } >= Reruns::ATTEMPTS
      end

      def shown(github, wanted) = running(github) || telling(github, wanted) || Unshown.new

      def cancel(github) = going.each { github.cancel_run(it.id) }

      private

      def running(github) = going.first&.then { Shown.new(it.latest(@label), github) }

      def telling(github, wanted)
        # A run that the build cop stopped once a job had passed still shows
        # that pass.
        @runs.lazy.map { Shown.new(it.settled(github, @label), github) }
             .find { it.run.counted? || it.passes.of(wanted) }
      end

      def going = @runs.reject(&:ended?)
    end
  end
end
