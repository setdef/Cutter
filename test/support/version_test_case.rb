# frozen_string_literal: true

require "json"
require "stringio"
require "tmpdir"
require "cutter/version_command"
require "support/fake_github"
require "support/invoice_repository"
require "support/step_environment"

class VersionTestCase < Minitest::Test
  # Runs the version step against a FakeGitHub of acme/invoice, which a test
  # may replace, and reads what the run left: its exit status, its outputs,
  # its summary, its annotations, and the record it wrote, or nil.
  SHA = StepEnvironment::SHA
  # The commit of Cutter that the run's job checked out.
  PIN = "c0ffee0#{'0' * 33}".freeze
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD)
    @out = StringIO.new
    @status = nil
    @files = {}
  end

  private

  attr_reader :github, :status

  def run_with(overrides = {})
    Dir.mktmpdir { run_in(File.join(it, "cutter-version", "version.json"), overrides) }
  end

  def run_in(record, overrides)
    StepEnvironment.open({ "CUTTER_VERSION_RECORD" => record, "CUTTER_WORKFLOW_SHA" => PIN, **overrides }) do |env|
      @status = Cutter::VersionCommand.new(env, @out).run(@github)
      @files = { outputs: File.read(env.fetch("GITHUB_OUTPUT")), summary: File.read(env.fetch("GITHUB_STEP_SUMMARY")),
                 record: (JSON.parse(File.read(record)) if File.exist?(record)) }
    end
  end

  def outputs = @files.fetch(:outputs)

  def summary = @files.fetch(:summary)

  def record = @files.fetch(:record)

  def tags = record.fetch("tags")

  def annotations = @out.string
end
