# frozen_string_literal: true

require "test_helper"
require "support/patch_changelog"
require "support/record_step_test_case"

class RecordStepBesideStableTest < RecordStepTestCase
  # Cutter released v1.1.0 from TAGGED, a version commit on the commit before
  # trunk's newest, and `stable` is at v1.0.0.
  VARIABLES = RecordStepTestCase::VARIABLES.merge("GITHUB_REF_NAME" => "v1.1.0").freeze
  TAGGED = InvoiceRepository::TAGGED
  STABLE = "1a0b0c0".ljust(40, "0").freeze
  PASSED = "5b0c1d2".ljust(40, "0").freeze
  HELD = { trunk: [STABLE, PASSED, "c0ffee0".ljust(40, "0")], beside: { TAGGED => PASSED }, stable: STABLE,
           tags: { "v1.0.0" => STABLE, "v1.1.0" => TAGGED }, releases: %w[v1.0.0 v1.1.0],
           files: { ["CHANGELOG.md", STABLE] => PatchChangelog::RELEASED,
                    ["CHANGELOG.md", TAGGED] => PatchChangelog::TRUNK } }.freeze

  def test_moves_stable_to_a_released_commit_that_no_branch_holds
    @github = FakeGitHub.new(**HELD)
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => PatchChangelog::TRUNK })
    record

    assert_equal [FakeStable::Moved.new("stable", TAGGED, STABLE, :run)], github.moved
  end
end
