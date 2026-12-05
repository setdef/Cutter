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
    unpushed($ERROR_INFO.to_s)
  end

  private

  def settle(result)
    case result
    when RaisedPins::UNCHANGED then pass("No pin needs raising")
    when Cutter::BranchCommit::PUSHED then started
    when Cutter::PushAnswer::RACED then unpushed("#{@checkout.branch} moved under every try to raise the pins")
    when Cutter::PushAnswer::FAILED then unpushed("git push failed")
    else unpushed(result.to_s)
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

  def unpushed(reason)
    # This is the run that published the release, so a failure here would turn
    # it red, and the build cop would judge the release's commits for it.
    message = "#{reason}; the next release's job raises the pins"
    @step.note(message, message)
    0
  end
end
