# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "support/fake_ancestry"
require "support/linear_history"

module FakeHistory
  include FakeAncestry

  def on_branch?(commit, branch)
    @requests << :on_branch?
    histories.fetch(branch, LinearHistory.new([])).hold?(standing(commit))
  end

  def commits(base, head)
    @requests << :commits
    histories.values.find { it.hold?(head) }.between(base, head, @held.messages)
  end

  def own_commits(head)
    @requests << :own_commits
    histories.values.find { it.hold?(head) }.upto(head, @held.messages).reverse.select(&:released_tags)
  end

  def changed_files(commit)
    @requests << :changed_files
    Cutter::BuildCop::ChangedFiles.new(@held.changed.fetch(commit))
  end

  private

  def histories = { "trunk" => @held.trunk, **@held.branches }.transform_values { LinearHistory.new(it) }
end
