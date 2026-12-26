# frozen_string_literal: true

require_relative "evidence"
require_relative "rerun_limit"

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

      def shown(github, wanted) = Evidence.new(github, wanted, @label).in(@runs)

      def going = @runs.reject(&:ended?)
    end
  end
end
