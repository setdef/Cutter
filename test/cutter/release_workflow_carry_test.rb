# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowCarryTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  STEPS = WORKFLOW.fetch("jobs").fetch("release").fetch("steps")
  CARRY = STEPS.find { it["name"] == "Carry fixes to the release lines" }.freeze

  def test_carries_after_the_record_step
    assert_equal(["Record the release", "Carry fixes to the release lines"], STEPS.last(2).map { it["name"] })
  end

  def test_runs_in_a_run_that_published_or_a_run_of_a_release_line_but_never_for_a_pull_request
    assert_equal "steps.release.outputs.published == 'true' || steps.ruby.outcome == 'success' && " \
                 "github.event_name != 'pull_request' && github.ref_type == 'branch' && " \
                 "contains(github.ref_name, 'release/')", CARRY.fetch("if")
  end

  def test_hands_the_token_and_the_key_to_the_carry_step_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_APP_PRIVATE_KEY\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u CUTTER_APP_PRIVATE_KEY ruby cutter/exe/carry", CARRY.fetch("run")
  end

  def test_hands_the_carry_step_what_the_release_step_published
    assert_equal %w[published releases].map { "${{ steps.release.outputs.#{it} }}" },
                 CARRY.fetch("env").values_at("CUTTER_PUBLISHED", "CUTTER_RELEASES")
  end

  def test_files_an_issue_for_a_line_a_person_has_to_put_right
    assert_equal "true", CARRY.fetch("env").fetch("CUTTER_ISSUES")
  end
end
