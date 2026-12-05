# frozen_string_literal: true

require "English"
require_relative "../lib/cutter/branch_commit"
require_relative "../lib/cutter/git"
require_relative "../lib/cutter/github/error"
require_relative "../lib/cutter/push_answer"
require_relative "raised_pins"

class PinsLanding
  def initialize(checkout:, github:, workflow:, step:)
    @checkout = checkout
    @github = github
    @workflow = workflow
    @step = step
  end

  def land(version, commit)
    settle(RaisedPins.new(@checkout, version, commit).tried)
  rescue Cutter::GitFailure
    stop($ERROR_INFO.to_s)
  end

  private

  def settle(result)
    case result
    when RaisedPins::UNCHANGED then pass("No pin needs raising")
    when Cutter::BranchCommit::PUSHED then started
    when Cutter::PushAnswer::RACED then stop("#{@checkout.branch} moved under every try to raise the pins")
    else stop(result.to_s)
    end
  end

  def started
    branch = @checkout.branch
    # A push with the run's token starts no workflow, so CI tests the commit
    # only when it is asked to.
    @github.start_workflow(@workflow, branch)
    pass("Raised the pins on #{branch}, and started #{@workflow} there")
  rescue Cutter::GitHub::Error
    @step.warning("Raised the pins on #{branch}, and #{@workflow} did not start on #{branch}: #{$ERROR_INFO}")
    0
  end

  def pass(message)
    @step.notice(message)
    0
  end

  def stop(message)
    @step.error(message)
    1
  end
end
