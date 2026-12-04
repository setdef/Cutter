# frozen_string_literal: true

require_relative "../git"
require_relative "refusal"

module Cutter
  module CommandLine
    class Repository
      TOPLEVEL = %w[rev-parse --show-toplevel].freeze

      def initialize(folder, trace, command)
        @folder = folder
        @trace = trace
        @command = command
      end

      def root
        @trace.puts("+ git -C #{@folder} #{TOPLEVEL.join(' ')}")
        out, found, = Git.new(@folder, @trace).try(TOPLEVEL)
        found ? out.chomp : raise(Refusal, "no git repository at #{@folder}; #{advice}")
      end

      private

      def advice = "run cutter #{@command} in one, or name one with -C DIR"
    end
  end
end
