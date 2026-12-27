# frozen_string_literal: true

require_relative "../build_cop/commit"

module Cutter
  module CommandLine
    class OffBranchTag
      # The name of a tag, and the SHA, the parents, and the subject of the
      # commit that its tag object points at. A tag without an object, which
      # Cutter never makes, has none of those three.
      FORMAT = "%(refname:lstrip=2)%00%(*objectname)%00%(*parent)%00%(*subject)"

      def self.listed(git)
        list = ["for-each-ref", "--no-merged=HEAD", "--format=#{FORMAT}", "refs/tags"]
        # A repository with no commit has no HEAD, and git then lists none.
        out, = git.try(list)
        out.lines(chomp: true).map { new(it.split("\0", -1)) }
      end

      def initialize(fields)
        @fields = fields
      end

      def name = @fields.fetch(0)

      def base = BuildCop::Commit.new(sha: @fields.fetch(1), message: @fields.fetch(3), parents:).version_base

      private

      def parents = @fields.fetch(2).split
    end
  end
end
