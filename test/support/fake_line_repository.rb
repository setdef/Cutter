# frozen_string_literal: true

module FakeLineRepository
  Pointed = Data.define(:branch, :commit, :token)

  class Branch
    def initialize(name, commit, token, requests)
      # One branch, which records each time a test's code points it.
      @name = name
      @commit = commit
      @token = token
      @requests = requests
    end

    attr_reader :commit

    def point(target) = @requests << Pointed.new(@name, target, @token)
  end

  def tags = @held.tags

  def release?(tag) = @held.releases.include?(tag)

  def on_branch?(commit, branch) = { "trunk" => @held.trunk }.fetch(branch, []).include?(commit)

  def jobs = @held.jobs

  def branch(name) = Branch.new(name, @held.branches[name], :run, @requests)

  def branch_with_app(name) = Branch.new(name, @held.branches[name], :app, @requests)
end
