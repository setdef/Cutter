# frozen_string_literal: true

module FakeOwnCommits
  # What a FakeCI answers about Cutter's commits, and the runs that made them.

  def run(id)
    requests << :run
    held.older[id]
  end

  def own_commits(head)
    requests << :own_commits
    held.between(nil, head).reverse.select(&:released_tags)
  end
end
