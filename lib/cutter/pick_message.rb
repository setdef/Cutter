# frozen_string_literal: true

require_relative "checkout"

module Cutter
  class PickMessage
    # What git adds to the message of a cherry-pick that conflicts, after the
    # line that names the commit.
    CONFLICTS = /\n# Conflicts:\n(?:#\t[^\n]*\n)+\z/
    # The cherry-pick keeps the fix's author, as `git cherry-pick` does, and
    # is committed as the account the run's token acts as.
    COMMITTER = Checkout::IDENTITY.slice("GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL").freeze

    def initialize(git, folder)
      @git = git
      @folder = folder
    end

    def commit(fix)
      @git.run(["commit", "-q", "--cleanup=whitespace", "-F", message], variables: author(fix).merge(COMMITTER))
      nil
    end

    private

    def message
      # git wrote the fix's message, with the line `(cherry picked from
      # commit SHA)` that `-x` adds, where `git commit` reads it.
      path = File.join(@folder, @git.run(%w[rev-parse --git-path MERGE_MSG]).strip)
      File.write(path, File.read(path).sub(CONFLICTS, "\n"))
      path
    end

    def author(fix)
      name, email, date = @git.run(["show", "-s", "--format=%an%x00%ae%x00%aI", fix.sha]).chomp.split("\0")
      { "GIT_AUTHOR_NAME" => name.to_s, "GIT_AUTHOR_EMAIL" => email.to_s, "GIT_AUTHOR_DATE" => date.to_s }
    end
  end
end
