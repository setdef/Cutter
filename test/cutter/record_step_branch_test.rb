# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepBranchTest < RecordStepTestCase
  BRANCH = "release/1.0"

  def test_starts_the_callers_ci_workflow_on_the_branch_it_recorded_on
    on_branch(TRUNK)
    record

    assert_equal [[FakeGitHub::Started.new("ci.yml", BRANCH)],
                  "Recorded v0.4.0 on #{BRANCH} in #{checkout.tip}, and started ci.yml there.\n"], [started, summary]
  end

  def test_names_the_branch_whose_changelog_is_no_file
    on_branch({ "README.md" => "# Invoice\n" })

    assert_equal [1, "CHANGELOG.md at c0ffee0 on #{BRANCH} is not a file\n"], [record, summary]
  end

  def test_names_the_branch_that_moved_under_every_try
    on_branch(TRUNK, answers: [FakeCheckout::LOST] * 3)
    record

    assert_equal "#{BRANCH} moved under every try to record v0.4.0; run the release job again to record it\n", summary
  end

  def test_names_the_branch_that_records_the_release_already
    on_branch({ "CHANGELOG.md" => InvoiceChangelog::RECORDED })
    record

    assert_equal ["Cutter: CHANGELOG.md at c0ffee0 on #{BRANCH} has a ## [0.4.0] heading, so #{BRANCH} already " \
                  "records v0.4.0\n",
                  "The changelog on #{BRANCH} already records v0.4.0, so Cutter made no commit and started no " \
                  "workflow there.\n"], [log.string, summary]
  end

  private

  def on_branch(files, answers: []) = @checkout = FakeCheckout.new(files, answers:, branch: BRANCH)
end
