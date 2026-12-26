# frozen_string_literal: true

require_relative "rerun_limit"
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

      def created = @runs.fetch(-1).created

      def attempts = @runs.size

      def going? = going.any?

      def spent?
        # Each run that GitHub canceled shows as little as a canceled attempt.
        @runs.count { !it.latest(@label).attempt.told? } >= RerunLimit::ATTEMPTS
      end

      def shown(github, wanted) = running(github) || telling(github, wanted) || Unshown.new

      def going = @runs.reject(&:ended?)

      private

      def running(github) = going.first&.then { Shown.new(it.latest(@label), github) }

      def telling(github, wanted)
        # A run that the build cop stopped once a job had passed still shows
        # that pass.
        @runs.lazy.map { Shown.new(it.settled(github, @label), github) }.find { it.tells?(wanted) }
      end
    end
  end
end
