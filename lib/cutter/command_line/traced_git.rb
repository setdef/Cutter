# frozen_string_literal: true

require_relative "../git"

module Cutter
  module CommandLine
    class TracedGit
      TOPLEVEL = %w[rev-parse --show-toplevel].freeze

      def initialize(folder, trace)
        @folder = folder
        @trace = trace
        @git = Git.new(folder, trace)
      end

      def try(words) = traced(words) { @git.try(words) }

      def run(words) = traced(words) { @git.run(words) }

      def top
        out, found, = try(TOPLEVEL)
        out.chomp if found
      end

      def own_head
        top = self.top
        # A folder of another repository, as when Cutter's code is copied into
        # a project, gives that repository's commit, which is no commit of
        # Cutter's.
        run(%w[rev-parse HEAD]).chomp if top && File.identical?(top, @folder)
      end

      private

      def traced(words)
        @trace.puts("+ git -C #{@folder} #{words.join(' ')}")
        yield
      end
    end
  end
end
