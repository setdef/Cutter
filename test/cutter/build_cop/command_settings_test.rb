# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandSettingsTest < BuildCopSettingsTestCase
  def test_reads_the_file_at_the_commit_the_run_is_for
    with_file(nil)
    command

    assert_equal [[FILE, StepEnvironment::SHA]], github.read
  end

  def test_reads_the_per_push_workflow_from_the_file
    with_file("per-push-workflow: per-push.yml\n")
    command

    assert_equal %w[ci.yml per-push.yml], workflows
  end
end
