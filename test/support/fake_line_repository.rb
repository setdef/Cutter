# frozen_string_literal: true

module FakeLineRepository
  Pointed = Data.define(:branch, :commit, :token)

  # One branch, which records each time a test's code creates it.
  Branch = Data.define(:name, :held, :token, :requests, :refuses, :branches, :appears) do
    def commit = held.tap { raise it if it.is_a?(StandardError) }

    def create(target)
      # A person's branch that came first is what makes GitHub refuse.
      branches[name] = appears if appears
      refuses&.then { raise it }
      requests << Pointed.new(name, target, token)
    end
  end

  def tags = @held.tags

  def release?(tag) = @held.releases.include?(tag)

  def on_branch?(commit, branch) = { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)

  def jobs = @held.jobs

  def branch(name) = branch_of(name, :run)

  def branch_with_app(name) = branch_of(name, :app)

  private

  def branch_of(name, token)
    branches = @held.branches
    Branch.new(name, branches[name], token, @requests, @held.refuses, branches, @held.appears)
  end
end
