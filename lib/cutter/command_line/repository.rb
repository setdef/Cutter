# frozen_string_literal: true

require_relative "local_branches"
require_relative "refusal"
require_relative "tagged_tree"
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

      def origin
        address, = TracedGit.new(root, @trace).try(%w[remote get-url origin])
        address.chomp
      end

      def names?(word)
        # Markdown may tell of a name that the project no longer has.
        whole = "(^|[^A-Za-z0-9._~/@-])#{Regexp.escape(word)}($|[^A-Za-z0-9._~-])"
        _, found, = TracedGit.new(root, @trace).try(["grep", "--quiet", "-E", "-e", whole, "--", ":!*.md"])
        found
      end

      def files
        # Each path is whole after -z, whatever characters it holds, where
        # git otherwise quotes some.
        TracedGit.new(root, @trace).run(%w[ls-files -z]).split("\0")
      end

      def merged_tags
        # A repository with no commit has no HEAD, and no release before it.
        out, found, = TracedGit.new(root, @trace).try(%w[tag --merged HEAD])
        found ? out.lines(chomp: true) : []
      end

      def branches = LocalBranches.new(TracedGit.new(root, @trace))

      def tagged(tag) = TaggedTree.new(TracedGit.new(root, @trace), tag)

      def tags = TracedGit.new(root, @trace).run(%w[tag --list]).lines(chomp: true)

      private

      def located = TracedGit.new(@folder, @trace).top || raise(Refusal, "no git repository at #{@folder}; #{advice}")

      def advice = "run cutter #{@command} in one, or name one with -C DIR"
    end
  end
end
