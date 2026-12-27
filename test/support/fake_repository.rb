# frozen_string_literal: true

module FakeRepository
  # When every release was published: half past midnight in UTC+05:00, which
  # is the evening before in UTC.
  PUBLISHED_AT = Time.new(2026, 11, 2, 0, 30, 0, "+05:00")

  def published_at(_tag)
    @requests << :published_at
    PUBLISHED_AT
  end

  def tags
    @requests << :tags
    @held.tags
  end

  def file(path, commit)
    @requests << :file
    @held.files[[path, commit]]
  end

  def bytes(path, commit) = file(path, commit)&.b

  def tree(commit)
    @requests << :tree
    @held.files.keys.group_by(&:last).fetch(commit, []).map(&:first)
  end
end
