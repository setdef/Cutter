# frozen_string_literal: true

module FakeRepository
  def tags
    @requests << :tags
    @held.tags
  end

  def file(path, commit)
    @requests << :file
    @held.files[[path, commit]]
  end

  def tree(commit)
    @requests << :tree
    @held.files.keys.group_by(&:last).fetch(commit, []).map(&:first)
  end
end
