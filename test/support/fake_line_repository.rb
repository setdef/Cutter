# frozen_string_literal: true

module FakeLineRepository
  # One branch, at the commit its tip is, or none when it doesn't exist.
  Branch = Data.define(:commit)

  def tags = @held.tags

  def release?(tag) = @held.releases.include?(tag)

  def on_branch?(commit, branch) = { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)

  def jobs = @held.jobs

  def branch(name) = Branch.new(@held.branches[name])
end
