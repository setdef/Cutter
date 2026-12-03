# frozen_string_literal: true

require "stringio"
require_relative "../lib/cutter/git"

class GitHistory
  TRUNK = "refs/remotes/origin/trunk"

  def initialize(directory)
    @directory = directory
    @git = Cutter::Git.new(directory, StringIO.new)
  end

  def run(*arguments)
    output, passed, error = @git.try(arguments)
    passed ? output : raise("git #{arguments.first} failed in #{@directory}: #{error}")
  end

  def ahead
    # A clone that has no origin/trunk, such as a build machine's, can't tell
    # which commits are new, so it has none to name.
    return [] unless @git.try(["rev-parse", "--verify", "--quiet", TRUNK])[1]

    run("rev-list", "--reverse", "#{TRUNK}..HEAD").split
  end

  def shallow? = run("rev-parse", "--is-shallow-repository").strip == "true"

  def file_at(revision, path)
    return "" if run("ls-tree", "--name-only", revision, "--", path).empty?

    run("cat-file", "blob", "#{revision}:#{path}")
  end
end
