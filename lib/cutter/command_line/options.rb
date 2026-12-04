# frozen_string_literal: true

module Cutter
  module CommandLine
    class Options
      def initialize(chosen)
        @chosen = chosen
      end

      def help? = @chosen.key?(:help)

      def version? = @chosen.key?(:version)
    end
  end
end
