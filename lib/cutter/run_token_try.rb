# frozen_string_literal: true

require_relative "github/error"

module Cutter
  class RunTokenTry
    def initialize(github, commit)
      @github = github
      @commit = commit
    end

    def refused?
      yield
      false
    rescue GitHub::Error
      # GitHub takes a ref at a commit whose every workflow file is at the tip
      # of some branch, and documents no such rule, so Cutter asks it instead
      # of working the answer out. Its 403 doesn't say why: where the files are
      # the default branch's, the cause is the caller's setup, and the App's
      # token mustn't get past that.
      error = GitHub::Error.caught
      raise error unless error.forbidden? && @github.workflows_differ?(@commit)

      true
    end
  end
end
