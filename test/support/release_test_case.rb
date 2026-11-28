# frozen_string_literal: true

require "support/artifact_folder"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/release"

# The tests of Cutter::Release. Each test releases a tag of Invoice from a
# FakeGitHub whose run passed, with an artifact that holds one gem, unless
# the test changes them first.
class ReleaseTestCase < Minitest::Test
  OWN_ID = 99
  PASSED = [Cutter::Job.new(1, "test", "success"), Cutter::Job.new(OWN_ID, "release / release", nil)].freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED)
    @files = { "invoice-0.4.0.gem" => "gem" }
    @title = "Invoice"
  end

  private

  attr_reader :github

  def github_with(**state)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, **state)
  end

  def empty_artifact = @files = {}

  def release(tag, folder)
    artifact = Cutter::Artifact.new("release", folder, @github)
    Cutter::Release.new(tag: Cutter::Tag.new(tag), title: @title, artifact:, commit: FakeGitHub::COMMIT)
  end

  def publish(tag) = ArtifactFolder.open(@files) { |folder| release(tag, folder).publish(@github) }

  def problem(tag = "v0.4.0") = ArtifactFolder.open(@files) { |folder| release(tag, folder).problem(@github, OWN_ID) }
end
