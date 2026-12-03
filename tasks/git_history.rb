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

  def holds?(revision)
    # A partial clone fetches an object it lacks from its remote, in silence
    # and with no time limit, which asking whether it has the object must not do.
    @git.try(["rev-parse", "--verify", "--quiet", "#{revision}^{commit}"], variables: { "GIT_NO_LAZY_FETCH" => "1" })[1]
  end

  def reverted(commit, onto)
    # git would also make the merge for a commit made on a side branch, which
    # `onto` could not revert.
    return unless ancestor?(commit, onto)

    # git reverts a commit by merging its parent into the branch, with the
    # commit as the merge's base. `commit` is a SHA that a commit message
    # names, which Cutter's own pattern for it keeps to hexadecimal digits.
    tree, status = @git.attempt(["merge-tree", "--write-tree", "--merge-base=#{commit}", onto, "#{commit}^"])
    tree.lines.first.to_s.strip if status.success?
  end

  def file_at(revision, path)
    return "" if run("ls-tree", "--name-only", revision, "--", path).empty?

    run("cat-file", "blob", "#{revision}:#{path}")
  end

  private

  def ancestor?(commit, onto) = @git.attempt(["merge-base", "--is-ancestor", commit, onto]).last.success?
end
