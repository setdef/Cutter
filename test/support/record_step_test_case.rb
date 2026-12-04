# frozen_string_literal: true

require "stringio"
require "cutter/issues"
require "cutter/record_step"
require "cutter/step"
require "support/fake_checkout"
require "support/fake_command"
require "support/fake_github"
require "support/fake_tracker"
require "support/invoice_repository"
require "support/step_environment"

class RecordStepTestCase < Minitest::Test
  TRUNK = { "CHANGELOG.md" => InvoiceChangelog::TAGGED, "VERSION" => "0.3.2\n" }.freeze
  VARIABLES = { "GITHUB_SERVER_URL" => "https://github.com", "CUTTER_RECORD_COMMAND" => "",
                "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0" }.freeze
  # Ten past one in the morning in UTC+05:00, which is the evening before
  # in UTC.
  PUBLISHED = Time.new(2026, 11, 28, 1, 10, 0, "+05:00")

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD)
    @checkout = FakeCheckout.new(TRUNK)
    @command = FakeCommand.new
    @written = { out: StringIO.new, log: StringIO.new }
  end

  private

  attr_reader :github, :checkout, :command

  def record
    StepEnvironment.open(variables) do |env|
      @written[:status] = step(env).run(@github, checkouts, @command)
      @written[:summary] = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      @written.fetch(:status)
    end
  end

  def step(env)
    out = Cutter::Step.new(env, self.out)
    Cutter::RecordStep.new(Cutter::RecordInputs.new(env, log, PUBLISHED), out, Cutter::Issues.desk(env, tracker, out))
  end

  def variables = self.class::VARIABLES

  def tracker = @tracker ||= FakeTracker.new

  def others = []

  def checkouts = [@checkout, *others].to_h { [it.branch, it] }.method(:fetch)

  def out = @written.fetch(:out)

  def log = @written.fetch(:log)

  def summary = @written.fetch(:summary)

  def started = github.requests.grep(FakeGitHub::Started)

  def pushed = checkout.pushed

  def pushed_file(path) = pushed.last.files.fetch(path)
end
