# frozen_string_literal: true

require "support/patch_repository"
require "support/record_step_test_case"

class PatchRecordTestCase < RecordStepTestCase
  BRANCH = PatchRepository::BRANCH
  VARIABLES = RecordStepTestCase::VARIABLES.merge("GITHUB_REF_NAME" => "v1.0.1").freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**PatchRepository::HELD)
    on_branch({ "CHANGELOG.md" => PatchChangelog::TAGGED })
  end

  private

  def others = [trunk]

  def on_branch(files, answers: []) = @checkout = FakeCheckout.new(files, answers:, branch: BRANCH)

  def trunk = @trunk ||= FakeCheckout.new({ "CHANGELOG.md" => PatchChangelog::TRUNK })
end
