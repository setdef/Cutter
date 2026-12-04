# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandSettingsDefaultTest < BuildCopSettingsTestCase
  def test_takes_the_inputs_documented_default_for_a_key_the_file_leaves_out
    with_file("build-cop: {days: 1}\n", "v1.0.0" => [])
    command("CUTTER_BRANCHES" => "hotfix", "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml")

    assert_includes summary, "guards, trunk release/\\*, began in the last 1 days"
    assert_equal %w[ci.yml], workflows
  end

  def test_takes_the_inputs_from_a_file_with_no_build_cop
    with_file("title: Invoice\n", "hotfix" => held.fetch(:runs))
    command("CUTTER_DAYS" => "1", "CUTTER_BRANCHES" => "hotfix", "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml")

    assert_equal [DAY, %w[ci.yml per-push.yml]], [since, workflows]
  end

  def test_works_from_the_inputs_without_the_file
    command("CUTTER_DAYS" => "1")

    assert_equal DAY, since
  end
end
