# frozen_string_literal: true

module Cutter
  module CommandLine
    class Console
      def initialize(env, out, err)
        @env = env
        @out = out
        @err = err
      end

      # @dynamic out, err
      attr_reader :out, :err

      def debug?(words)
        # `DEBUG` asks for what --debug shows, as many programs read it,
        # unless it is empty.
        words.debug? || !@env["DEBUG"].to_s.empty?
      end
    end
  end
end
