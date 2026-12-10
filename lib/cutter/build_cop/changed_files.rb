# frozen_string_literal: true

module Cutter
  module BuildCop
    class ChangedFiles
      # @dynamic paths
      attr_reader :paths

      def initialize(paths)
        @paths = paths
      end
    end
  end
end
