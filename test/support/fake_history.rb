# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "support/linear_history"

module FakeHistory
  def ancestor?(commit, descendant)
    @requests << :ancestor?
    histories.values.any? { it.before?(@held.beside.fetch(commit, commit), descendant) }
  end

  def in_history?(commit, descendant)
    @requests << :in_history?
    histories.values.any? { it.before?(commit, descendant) }
  end

  def on_branch?(commit, branch)
    @requests << :on_branch?
    histories.fetch(branch, LinearHistory.new([])).hold?(commit)
  end

  def contains?(head, commit)
    @requests << :contains?
    head == commit || histories.values.any? { it.before?(commit, head) }
  end

  def commits(base, head)
    @requests << :commits
    histories.values.find { it.hold?(head) }.between(base, head, @held.messages)
  end

  def changed_files(commit)
    @requests << :changed_files
    Cutter::BuildCop::ChangedFiles.new(@held.changed.fetch(commit))
  end

  private

  def histories = { "trunk" => @held.trunk, **@held.branches }.transform_values { LinearHistory.new(it) }
end
