# frozen_string_literal: true

module FakeLineRepository
  Pointed = Data.define(:branch, :commit, :token)

  # One branch, which records each time a test's code creates it.
  Branch = Data.define(:name, :commit, :token, :requests, :refuses) do
    def create(target)
      refuses&.then { raise it }
      requests << Pointed.new(name, target, token)
    end
  end

  def tags = @held.tags

  def release?(tag) = @held.releases.include?(tag)

  def on_branch?(commit, branch) = { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)

  def jobs = @held.jobs

  def branch(name) = Branch.new(name, @held.branches[name], :run, @requests, @held.refuses)

  def branch_with_app(name) = Branch.new(name, @held.branches[name], :app, @requests, @held.refuses)
end
