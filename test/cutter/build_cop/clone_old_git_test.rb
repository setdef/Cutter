# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/clone"
require "cutter/checkout"

class BuildCopCloneOldGitTest < Minitest::Test
  LATER = "a" * 40
  COMMIT = "b" * 40

  Status = Struct.new(:exitstatus) do
    def success? = exitstatus.zero?
  end

  OLD_GIT = 129
  CONFLICT = 1
  NOT_FOUND = 128

  class Git
    def initialize(status)
      @status = Status.new(status)
      @tree = "f" * 40
    end

    def attempt(*) = ["", @status]

    def run(*, **) = @tree
  end

  class Checkout < Cutter::Checkout
    def initialize(git) = super(git, "", nil)

    def branch = "trunk"

    def fetch(*, **) = nil
  end

  def self.clone_on(status)
    git = Git.new(status)
    Cutter::BuildCop::Clone.new(Checkout.new(git), git)
  end

  def test_stops_for_a_git_that_doesnt_know_the_option_of_merge_tree
    stopped = assert_raises(Cutter::OldGit) { self.class.clone_on(OLD_GIT).undoes?(LATER, COMMIT) }

    assert_equal "the build cop needs git 2.40 or later: this runner's git doesn't know `git merge-tree --merge-base`",
                 stopped.message
  end

  def test_tells_that_a_commit_whose_merge_conflicts_undoes_nothing
    refute self.class.clone_on(CONFLICT).undoes?(LATER, COMMIT)
  end

  def test_tells_that_a_commit_git_cant_merge_undoes_nothing
    refute self.class.clone_on(NOT_FOUND).undoes?(LATER, COMMIT)
  end
end
