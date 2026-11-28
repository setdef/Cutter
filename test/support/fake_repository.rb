# frozen_string_literal: true

module FakeRepository
  def tags
    @requests << :tags
    @held.tags
  end

  def ancestor?(commit, descendant)
    @requests << :ancestor?
    trunk = @held.trunk
    [commit, descendant].all? { trunk.include?(it) } && trunk.index(commit).to_i < trunk.index(descendant).to_i
  end

  def file(path, commit)
    @requests << :file
    @held.files[[path, commit]]
  end

  def on_branch?(commit, branch)
    @requests << :on_branch?
    { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)
  end
end
