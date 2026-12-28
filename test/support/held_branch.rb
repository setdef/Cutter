# frozen_string_literal: true

class HeldBranch
  def initialize(name, commits)
    # The branch's commits, oldest first.
    @name = name
    @commits = commits
  end

  def between(base, head)
    # A head that comes before the base has no commits that the base lacks.
    upto(head == @name ? @commits.last.sha : head) - upto(base)
  end

  private

  def upto(commit)
    last = @commits.map(&:sha).index(commit)
    last ? @commits[..last] : []
  end
end
