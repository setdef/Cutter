# frozen_string_literal: true

require "cutter/github/error"

module FakeStable
  # A FakeGitHub answers of the branch `stable` from what it holds: the
  # commit the branch points at, or nil, in `stable`; whether the workflow
  # files at a commit differ from the default branch's, in `differing`: false,
  # `:elsewhere` when the tip of another branch has them, or true when none
  # has, so that GitHub refuses the run's token a ref there; and the
  # caller's GitHub App in `app`: nil for none, true for one, or the App's
  # problem. A move of a branch is recorded as one of these.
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

  class RefusedBranch < Branch
    def point(_target)
      # GitHub refuses the token the move.
      raise Cutter::GitHub::Error.answered("PATCH /repos/acme/invoice/git/refs/heads/stable", 403)
    end
  end

  def branch(name) = (refusing? ? RefusedBranch : Branch).new(name, tip_of(name), @requests, :run)

  def branch_with_app(name)
    @requests << :minted
    Branch.new(name, tip_of(name), @requests, :app)
  end

  def workflows_differ?(_commit)
    @requests << :workflows_differ?
    @held.differing ? true : false
  end

  def refusing?
    # Whether GitHub refuses the run's token a ref for the workflow files.
    @held.differing == true
  end

  def app? = @held.app == true

  def app_problem = (@held.app unless app?)

  def moved = @requests.grep(Moved)

  private

  def tip_of(name) = name == "stable" ? @held.stable : histories.fetch(name, LinearHistory.new([])).tip
end
