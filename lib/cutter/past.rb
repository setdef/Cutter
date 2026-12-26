# frozen_string_literal: true

require_relative "past_commit"
require_relative "raw_changes"

module Cutter
  class Past
    # A path is a file's name here, never a pattern.
    LITERAL = ["--literal-pathspecs"].freeze

    def initialize(git, release, tip)
      @git = git
      @release = release
      @tip = tip
      @texts = {}
    end

    def commits_by(email) = shas("--fixed-strings", "--author=<#{email}>", @tip, "--").map { commit(it) }

    def change(path, commit) = shas("-1", commit, "--", path).first&.then { commit(it) }

    def text(path, commit)
      # With no commit before the colon, git reads its index.
      return if commit.empty?

      place = "#{commit}:#{path}"
      @texts.fetch(place) { @texts[place] = blob(place) }
    end

    def rewritten(parent, commit)
      RawChanges.new(@git.run(["diff-tree", "-r", "-z", "--no-renames", parent, commit])).rewritten
    end

    private

    def blob(place)
      out, found = @git.try(["cat-file", "blob", place])
      out if found
    end

    def shas(*range) = @git.run(["log", "--format=%H", "^#{@release}", *range], config: LITERAL).split

    def commit(sha) = PastCommit.read(sha, @git.run(["cat-file", "commit", sha]))
  end
end
