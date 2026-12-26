# frozen_string_literal: true

require_relative "guard"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Guards
      def initialize(guarded, now)
        @guarded = guarded
        @wait = RunnerWait.new(now)
      end

      def of(pushed, batched, github)
        kept(batched.names | pushed.names).map do |name|
          Guard.new(pushed.branch(name, github, @wait), batched.branch(name, github, @wait))
        end
      end

      private

      def kept(names) = names.select { @guarded.include?(it) }.sort
    end
  end
end
