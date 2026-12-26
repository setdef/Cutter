# frozen_string_literal: true

require "cutter/per_push_workflow"
require "support/fake_github"

class PerPushWorkflowTestCase < Minitest::Test
  STARTED = FakeGitHub::Started.new("per-push.yml", "trunk")

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  private

  attr_reader :github

  def workflow = Cutter::PerPushWorkflow.new("per-push.yml", @github)
end
