# frozen_string_literal: true

module FakeOwnCommits
  # What a FakeCI answers about Cutter's commits, the runs that made them, and
  # the branches that they are on.

  def run(id)
    requests << :run
    held.older[id]
  end

  def line_tips(_prefix)
    requests << :line_tips
    held.names.to_h { [it, "0" * 40] }
  end

  def own_commits(head)
    requests << :own_commits
    held.between(nil, head).reverse.select(&:released_tags)
  end
end
