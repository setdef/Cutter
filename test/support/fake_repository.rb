# frozen_string_literal: true

module FakeRepository
  def tags
    @requests << :tags
    @held.tags
  end

  def ancestor?(commit, descendant)
    @requests << :ancestor?
    histories.values.any? { |history| FakeRepository.before?(history, commit, descendant) }
  end

  def self.before?(history, commit, descendant)
    [commit, descendant].all? { history.include?(it) } && history.index(commit).to_i < history.index(descendant).to_i
  end

  def file(path, commit)
    @requests << :file
    @held.files[[path, commit]]
  end

  def tree(commit)
    @requests << :tree
    # Every file the test holds at the commit, unless GitHub cut the tree
    # short.
    @held.files.filter_map { |(path, at), text| path if at == commit && text } unless @held.truncated
  end

  def on_branch?(commit, branch)
    @requests << :on_branch?
    histories.fetch(branch, []).include?(commit)
  end

  private

  def histories = { "trunk" => @held.trunk, **@held.branches }
end
