# frozen_string_literal: true

module Cutter
  module CommandLine
    class Options
      def initialize(chosen)
        @chosen = chosen
      end

      def help? = @chosen.key?(:help)

      def version? = @chosen.key?(:version)

      def debug? = @chosen.key?(:debug)

      def quiet? = @chosen.key?(:quiet)

      def directory = @chosen.fetch(:directory, ".")

      def config_files = Array(@chosen[:config])
    end
  end
end
