# frozen_string_literal: true

require "stringio"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/release_command"

# The tests of Cutter::ReleaseCommand. Each test runs the command in a
# StepEnvironment, with `overrides` in its variables, against a FakeGitHub
# of InvoiceRepository whose run passed, and keeps what the step wrote.
class CommandTestCase < Minitest::Test
  SHA = StepEnvironment::SHA
  PASSED = [Cutter::Job.new(1, "test", "success"), Cutter::Job.new(9, "release / release", nil)].freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED)
    @out = StringIO.new
    @err = StringIO.new
    @files = {}
  end

  private

  attr_reader :github, :out, :err

  def run_with(overrides = {})
    StepEnvironment.open(overrides) do |env|
      status = Cutter::ReleaseCommand.new(env, @out, @err).run(@github)
      @files = { output: File.read(env["GITHUB_OUTPUT"]), summary: File.read(env["GITHUB_STEP_SUMMARY"]) }
      status
    end
  end

  def outputs = @files.fetch(:output)

  def summary = @files.fetch(:summary)
end
