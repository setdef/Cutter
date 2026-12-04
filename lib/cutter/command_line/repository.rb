# frozen_string_literal: true

require_relative "refusal"
require_relative "traced_git"

module Cutter
  module CommandLine
    class Repository
      def initialize(folder, trace, command)
        @folder = folder
        @trace = trace
        @command = command
        @root = nil
      end

      def root = @root ||= located

      def files
        # Each path is whole after -z, whatever characters it holds, where
        # git otherwise quotes some.
        TracedGit.new(root, @trace).run(%w[ls-files -z]).split("\0")
      end

      def tags = TracedGit.new(root, @trace).run(%w[tag --list]).lines(chomp: true)

      private

      def located = TracedGit.new(@folder, @trace).top || raise(Refusal, "no git repository at #{@folder}; #{advice}")

      def advice = "run cutter #{@command} in one, or name one with -C DIR"
    end
  end
end
