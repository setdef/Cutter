# frozen_string_literal: true

require "stringio"
require "support/fake_checkout"
require "support/fake_github"
require "support/log_lines"
require "support/invoice_repository"
require "cutter/deprecations"
require "cutter/release_command"
require "support/fake_tracker"

class CommandTestCase < Minitest::Test
  SHA = StepEnvironment::SHA
  # The checkouts of a branch's tip that a version commit is made on.
  NO_CHECKOUTS = ->(_branch) { FakeCheckout.new({}) }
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

  def run_with(overrides = {}, checkouts = NO_CHECKOUTS)
    StepEnvironment.open(overrides) do |env|
      status = Cutter::ReleaseCommand.new(env, @out, @err, tracker).run(@github, checkouts)
      @files = { output: File.read(env["GITHUB_OUTPUT"]), summary: File.read(env["GITHUB_STEP_SUMMARY"]) }
      status
    end
  end

  # Holds the settings file `text` in the repository, at the commit the run
  # is for.
  def hold(text)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => text)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:, jobs: PASSED)
  end

  def tracker = @tracker ||= FakeTracker.new

  # A run says first that the inputs are deprecated, as LogLines explains.
  # ReleaseCommandDeprecationTest reads that notice, with #whole_annotations
  # and #whole_summary; the other tests read what follows it.
  def annotations = LogLines.annotations(out.string)

  def summary = whole_summary.delete_prefix("#{Cutter::Deprecations::INPUTS}\n")

  def whole_annotations = LogLines.whole(out.string)

  def whole_summary = @files.fetch(:summary)

  def outputs = @files.fetch(:output)
end
