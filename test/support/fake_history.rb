# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "support/linear_history"

module FakeHistory
  def ancestor?(commit, descendant)
    @requests << :ancestor?
    histories.values.any? { it.before?(commit, descendant) }
  end

  def on_branch?(commit, branch)
    @requests << :on_branch?
    histories.fetch(branch, LinearHistory.new([])).hold?(commit)
  end

  def commits(base, head)
    @requests << :commits
    history_of(head).between(base, head, @held.messages)
  end

  def changed_files(commit)
    @requests << :changed_files
    Cutter::BuildCop::ChangedFiles.new(@held.changed.fetch(commit))
  end

  private

  def history_of(head)
    # A test that sets no commits has no history to find `head` in.
    histories.fetch(head) { histories.values.find(-> { LinearHistory.new([]) }) { it.hold?(head) } }
  end

  def histories = { "trunk" => @held.trunk, **@held.branches }.transform_values { LinearHistory.new(it) }
end
