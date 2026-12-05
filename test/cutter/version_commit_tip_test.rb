# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitTipTest < VersionCommitTestCase
  LATER = "5b0c1d2#{'0' * 33}".freeze

  def test_writes_nothing_when_a_later_commit_changed_the_files
    tip({ GEM => version("0.4.1") })
    run_untagged

    assert_equal [[], []], [written, started]
  end

  def test_writes_on_the_new_tip_after_a_lost_race
    tip({ GEM => version("0.3.2") }, answers: [FakeCheckout::LOST])
    run_untagged

    assert_equal [2, [version("0.4.0")]], [checkout.fetches, written.map(&:last)]
  end

  def test_writes_nothing_while_another_job_of_the_run_failed
    declare(version("0.3.2"), jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])
    run_untagged

    assert_equal [[], 0], [written, checkout.fetches]
  end

  def test_writes_nothing_for_a_commit_a_later_tag_follows
    declare(version("0.3.2"), trunk: [*HELD.fetch(:trunk), LATER],
                              tags: { "v0.3.2" => InvoiceRepository::RELEASED, "v0.4.1" => LATER })
    run_untagged

    assert_equal [[], 0], [written, checkout.fetches]
  end
end
