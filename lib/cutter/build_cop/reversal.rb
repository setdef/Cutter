# frozen_string_literal: true

require_relative "../git"

module Cutter
  module BuildCop
    class Reversal
      # The status git exits with for a command line it can't read, as an
      # option an older git doesn't know.
      USAGE = 129
      TOO_OLD = "the build cop needs git 2.40 or later: this runner's git doesn't know `git merge-tree --merge-base`"

      def initialize(git, commit, onto)
        @git = git
        @commit = commit
        @onto = onto
      end

      def tree
        # git reverts a commit by merging its parent into the branch, with the
        # commit as the merge's base.
        answer, status = @git.attempt(["merge-tree", "--write-tree", "--merge-base=#{@commit}", @onto, "#{@commit}^"])
        # Without the option, the run would judge every revert as no revert.
        raise OldGit, TOO_OLD if status.exitstatus == USAGE

        answer.lines.first&.strip if status.success?
      end
    end
  end
end
