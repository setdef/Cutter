# frozen_string_literal: true

require_relative "conflicts"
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
        answer, status = @git.attempt(merge)
        # Without the option, the run would judge every revert as no revert.
        raise OldGit, TOO_OLD if status.exitstatus == USAGE

        status.success? ? answer.delete_suffix("\0") : Conflicts.new(@git, answer).tree
      end

      private

      def merge
        # git reverts a commit by merging its parent into the branch, with the
        # commit as the merge's base.
        ["merge-tree", "--write-tree", "-z", "--merge-base=#{@commit}", @onto, "#{@commit}^"]
      end
    end
  end
end
