# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepLineTest < CarryStepTestCase
  FAILED = [Cutter::Job.new(9, "release", nil), Cutter::Job.new(3, "test", "failure")].freeze

  def test_carries_onto_its_own_line_once_every_other_job_passed
    hold(jobs: [Cutter::Job.new(9, "release", nil), Cutter::Job.new(3, "test", "success")])

    assert_equal [0, "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n"], line_run
  end

  def test_carries_onto_its_own_line_in_a_run_that_skipped_a_job
    hold(jobs: [Cutter::Job.new(9, "release", nil), Cutter::Job.new(3, "test", "success"),
                Cutter::Job.new(4, "build", "skipped")])

    assert_equal [0, "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n"], line_run
  end

  def test_waits_while_another_job_of_the_run_hasnt_passed
    hold(jobs: [Cutter::Job.new(3, "test", nil)])

    assert_equal "release/1.0 waits for its CI run on aaaaaaa to end.\n", line_run.last
  end

  def test_carries_nothing_in_its_own_run_whose_other_job_failed
    hold(jobs: FAILED)

    assert_equal [0, "release/1.0 carries nothing from its CI run on aaaaaaa, whose other jobs didn't pass.\n"],
                 line_run
  end

  def test_files_nothing_and_clears_nothing_in_its_own_run_whose_other_job_failed
    hold(jobs: FAILED, verdicts: { "release/1.0" => :failed })

    line_run

    assert_equal [[], []], desk.settled
  end

  def test_leaves_a_line_that_moved_to_the_run_on_its_tip
    assert_equal "release/1.0 moved past ddddddd, so the run on its tip carries fixes.\n", line_run("d" * 40).last
  end

  def test_carries_nothing_with_no_release_from_trunk
    hold(releases: [])

    assert_equal [0, ""], line_run
  end

  def test_carries_nothing_onto_the_line_of_trunks_newest_minor
    hold(tags: { "v1.0.3" => V103 }, releases: %w[v1.0.3])

    assert_equal [0, ""], line_run
  end

  def test_carries_nothing_in_a_run_for_a_tag
    assert_equal [0, ""], unpublished("tag", "v1.0.4")
  end

  def test_carries_nothing_on_trunk
    assert_equal [0, ""], unpublished("branch", "trunk")
  end

  private

  def unpublished(type, name)
    carry("CUTTER_PUBLISHED" => "false", "GITHUB_REF_TYPE" => type, "GITHUB_REF_NAME" => name)
  end
end
