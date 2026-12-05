# frozen_string_literal: true

require "English"
require_relative "branch_commit"
require_relative "github/error"
require_relative "hold"
require_relative "push_answer"
require_relative "version_change"

module Cutter
  class VersionLanding
    # What happens after a stop that a later run may not meet again.
    LATER = "a later run writes them"

    def initialize(github, said)
      @github = github
      @said = said
    end

    def hold(result, checkout, token)
      return landed(checkout.tip[0, 7].to_s, token) if result == BranchCommit::PUSHED

      left(result) || @said.stopped(result.to_s)
    end

    private

    def left(result)
      why, level, next_step = reasons[result]
      @said.left(why, level, next_step) if why && level && next_step
    end

    def reasons
      branch = @said.branch
      { VersionChange::UNCHANGED => ["a later commit on #{branch} changed them", :notice, "that commit's run decides"],
        PushAnswer::RACED => ["#{branch} moved under every try to write them", :notice, LATER],
        PushAnswer::FAILED => ["git push failed", :warning, LATER] }
    end

    def landed(commit, token)
      wrote = @said.wrote(commit)
      # GitHub starts the workflows that run on a push for a push made with
      # the App's token, and none for one made with the run's.
      token.app? ? Hold.notice("#{wrote}, where the push starts your workflows") : started(wrote, commit)
    end

    def started(wrote, commit)
      workflow = @said.workflow
      branch = @said.branch
      @github.start_workflow(workflow, branch)
      Hold.notice("#{wrote}, and started #{workflow} there")
    rescue GitHub::Error
      Hold.warning("#{wrote}, and #{workflow} did not start there: #{$ERROR_INFO}; the next run on #{branch} tests " \
                   "#{commit}")
    end
  end
end
