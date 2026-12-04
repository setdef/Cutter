# frozen_string_literal: true

require "stringio"
require_relative "../lib/cutter/git"

class GitHistory
  TRUNK = "refs/remotes/origin/trunk"

  # A partial clone fetches an object it lacks from its remote, in silence and
  # with no time limit, which a check that reads history must not make it do.
  LAZY_FETCH_OFF = { "GIT_NO_LAZY_FETCH" => "1" }.freeze

  # The setting that makes a remote one that a clone asks for the objects it lacks.
  PROMISOR = '^remote\..*\.promisor$'

  class Partial < RuntimeError
    ADVICE = "Can't check the changelog: this repository is a partial clone and lacks an object the check reads, " \
             "and the check makes no request for it. Check out without `filter` and with `fetch-depth: 0` " \
             "in actions/checkout, or clone without `--filter`."

    def initialize = super(ADVICE)
  end

  def initialize(directory)
    @directory = directory
    @git = Cutter::Git.new(directory, StringIO.new, variables: LAZY_FETCH_OFF)
  end

  def run(*arguments)
    output, passed, error = @git.try(arguments)
    return output if passed

    raise Partial if partial?

    raise "git #{arguments.first} failed in #{@directory}: #{error}"
  end

  def ahead
    # A clone that has no origin/trunk, such as a build machine's, can't tell
    # which commits are new, so it has none to name.
    return [] unless @git.try(["rev-parse", "--verify", "--quiet", TRUNK])[1]

    run("rev-list", "--reverse", "#{TRUNK}..HEAD").split
  end

  def shallow? = run("rev-parse", "--is-shallow-repository").strip == "true"

  def partial? = @git.try(["config", "--get-regexp", PROMISOR])[1]

  def holds?(revision) = @git.try(["rev-parse", "--verify", "--quiet", "#{revision}^{commit}"])[1]

  def reverted(commit, onto)
    # git would also make the merge for a commit made on a side branch, which
    # `onto` could not revert.
    return unless ancestor?(commit, onto)

    # git reverts a commit by merging its parent into the branch, with the
    # commit as the merge's base. `commit` is a SHA that a commit message
    # names, which Cutter's own pattern for it keeps to hexadecimal digits.
    tree, status = @git.attempt(["merge-tree", "--write-tree", "--merge-base=#{commit}", onto, "#{commit}^"])
    return tree.lines.first.to_s.strip if status.success?

    # Exit 1 is a conflict. Any other failure of a partial clone is an object
    # it lacks, which no revert can be told from.
    raise Partial if status.exitstatus != 1 && partial?
  end

  def file_at(revision, path)
    return "" if run("ls-tree", "--name-only", revision, "--", path).empty?

    run("cat-file", "blob", "#{revision}:#{path}")
  end

  private

  def ancestor?(commit, onto) = @git.attempt(["merge-base", "--is-ancestor", commit, onto]).last.success?
end
