# frozen_string_literal: true

require "delegate"
require "stringio"
require "cutter/github/error"
require "cutter/push_answer"
require "cutter/step"
require "support/checkout_test_case"
require "support/pin_text"
require "tasks/pins_landing"

class PinsLandingTestCase < CheckoutTestCase
  include PinText

  LOST = "!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\n"

  class Dispatches
    attr_reader :started

    def initialize(refusal = nil)
      @refusal = refusal
      @started = []
    end

    def start_workflow(workflow, branch)
      raise Cutter::GitHub::Error, @refusal if @refusal

      @started << [workflow, branch]
    end
  end

  class Answered < SimpleDelegator
    def initialize(checkout, answer)
      super(checkout)
      @answer = answer
    end

    def push = Cutter::PushAnswer.new(@answer, false, branch)
  end

  private

  def dispatches = @dispatches ||= Dispatches.new

  def out = @out ||= StringIO.new

  def step = Cutter::Step.new({ "GITHUB_STEP_SUMMARY" => summary_file }, out)

  def summary_file = File.join(File.dirname(folder), "summary.md")

  def summary = File.read(summary_file)

  def land(text, landing_checkout = checkout)
    trunk.push("README.md" => text)
    checkout.fetch
    PinsLanding.new(checkout: landing_checkout, github: dispatches, workflow: "ci.yml", step:)
               .land("0.3.0", NEW_COMMIT)
  end
end
