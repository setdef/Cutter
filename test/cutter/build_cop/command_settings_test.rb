# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandSettingsTest < BuildCopSettingsTestCase
  GREEN = [ci_run(5, PASSED, "success")].freeze

  def test_reads_the_file_at_the_commit_the_run_is_for
    with_file(nil)
    command

    assert_equal [[FILE, StepEnvironment::SHA]], github.read
  end

  def test_reads_the_branches_from_the_file_and_not_the_input
    with_file("build-cop:\n  branches: [release/*, hotfix]\n", "trunk" => GREEN)
    command("CUTTER_BRANCHES" => "trunk")

    assert_includes summary, "guards, release/\\* hotfix, began"
  end

  def test_reads_the_days_from_the_file_and_not_the_input
    with_file("build-cop: {days: 0.5}\n")
    command("CUTTER_DAYS" => "3")

    assert_equal DAY + (12 * 3600), since
  end

  def test_reads_the_per_push_workflow_from_the_file_and_not_the_input
    with_file("build-cop: {per-push-workflow: per-push.yml}\n")
    command("CUTTER_PER_PUSH_WORKFLOW" => "")

    assert_equal %w[ci.yml per-push.yml], workflows
  end
end
