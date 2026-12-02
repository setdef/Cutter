# frozen_string_literal: true

module FakeStable
  # A FakeGitHub answers of the branch `stable` from what it holds: the
  # commit the branch points at, or nil, in `stable`; whether the workflow
  # files at a commit differ from the default branch's, in `differing`; and
  # the caller's GitHub App in `app`: nil for none, true for one, or the
  # App's problem. A move of a branch is recorded as one of these.
  Moved = Data.define(:branch, :commit, :from, :token)

  class Branch
    def initialize(name, held, requests, token)
      @name = name
      @held = held
      @requests = requests
      @token = token
    end

    def commit
      @requests << :branch_commit
      @held
    end

    def point(target) = @requests << Moved.new(@name, target, @held, @token)
  end

  def branch(name) = Branch.new(name, @held.stable, @requests, :run)

  def branch_with_app(name)
    @requests << :minted
    Branch.new(name, @held.stable, @requests, :app)
  end

  def workflows_differ?(_commit)
    @requests << :workflows_differ?
    @held.differing
  end

  def app? = @held.app == true

  def app_problem = (@held.app unless app?)

  def moved = @requests.grep(Moved)
end
