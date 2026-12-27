# frozen_string_literal: true

require_relative "off_branch_tag"

module Cutter
  module CommandLine
    class MergedTags
      # Windows ends a command line at 32,767 characters, and a commit takes
      # 41 of them.
      LIMIT = 500

      def initialize(git)
        @git = git
      end

      def names
        # A repository with no commit has no HEAD, and no release before it.
        out, found, = @git.try(%w[tag --merged HEAD])
        found ? out.lines(chomp: true) + standing : []
      end

      private

      def standing
        tags = OffBranchTag.listed(@git)
        bases = tags.filter_map(&:base).uniq
        held = bases - apart_from_head(bases)
        tags.select { held.include?(it.base) }.map(&:name)
      end

      def apart_from_head(commits)
        commits.each_slice(LIMIT).flat_map { @git.run(["rev-list", *it, "^HEAD", "--"]).split }
      end
    end
  end
end
