# frozen_string_literal: true

require_relative "../git"
require_relative "refusal"

module Cutter
  module CommandLine
    class Repository
      TOPLEVEL = %w[rev-parse --show-toplevel].freeze

      def initialize(folder, trace)
        @folder = folder
        @trace = trace
      end

      def root
        @trace.puts("+ git -C #{@folder} #{TOPLEVEL.join(' ')}")
        out, found, = Git.new(@folder, @trace).try(TOPLEVEL)
        raise Refusal, "no git repository at #{@folder}; run cutter lint in one, or name one with -C DIR" unless found

        out.chomp
      end
    end
  end
end
