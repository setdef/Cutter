# frozen_string_literal: true

# The questions a FakeGitHub answers about its repository's history: its
# tags, trunk's commits, and its files.
module FakeRepository
  def tags
    @requests << :tags
    @held.tags
  end

  # Knows only trunk's history, in which each commit comes after the one
  # before it.
  def ancestor?(commit, descendant)
    @requests << :ancestor?
    trunk = @held.trunk
    [commit, descendant].all? { trunk.include?(it) } && trunk.index(commit).to_i < trunk.index(descendant).to_i
  end

  def file(path, commit)
    @requests << :file
    @held.files[[path, commit]]
  end

  # Knows only trunk.
  def on_branch?(commit, branch)
    @requests << :on_branch?
    { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)
  end
end
