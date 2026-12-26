# frozen_string_literal: true

module Cutter
  module BuildCop
    class Blame
      # @dynamic commit
      attr_reader :commit

      def initialize(commit, why)
        @commit = commit
        @why = why
      end

      def to_s = @why
    end
  end
end
