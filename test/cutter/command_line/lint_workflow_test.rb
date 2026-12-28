# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintWorkflowTest < LintTestCase
  NAME = ".github/workflows/release.yml"
  RIGHT = <<~YAML
    on: push
    jobs:
      prepare:
        uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0
      test:
        needs: prepare
        steps:
          - uses: actions/checkout@v7
            with:
              ref: ${{ needs.prepare.outputs.commit }}
          - uses: actions/checkout@v7
            with: {repository: acme/other}
          - run: bin/test
      release:
        needs: [prepare, test]
        uses: setdef/Cutter/.github/workflows/release.yml@v3.0.0
      announce:
        needs: release
        steps:
          - uses: actions/checkout@v7
  YAML
  REF = "add ref: ${{ needs.prepare.outputs.commit }} under with:"

  def test_passes_a_workflow_whose_jobs_check_out_cutters_commit
    assert_equal [0, "No problems in CHANGELOG.md, #{NAME}.\n"], linted(RIGHT)
  end

  def test_finds_a_checkout_of_the_commit_that_was_pushed
    assert_problem "8:9: the job test checks out the commit you push, not Cutter's: #{REF}",
                   RIGHT.sub(/        with:\n          ref: .*\n/, "")
  end

  def test_finds_a_ref_that_is_empty_since_the_job_doesnt_need_prepare
    assert_problem "5:3: the job test reads needs.prepare, which is empty without needs: prepare",
                   RIGHT.sub("    needs: prepare\n", "")
  end

  def test_finds_a_job_that_the_release_doesnt_wait_for
    assert_problem "14:3: the job release doesn't wait for test, so Cutter may find it still running and release " \
                   "nothing: add test to its needs:", RIGHT.sub("[prepare, test]", "prepare")
  end

  def test_takes_a_job_that_another_waits_for_as_one_that_the_release_waits_for
    assert_equal 0, linted(RIGHT.sub("  test:\n", "  build:\n    needs: prepare\n  test:\n")
                                .sub("    needs: prepare\n    steps", "    needs: [prepare, build]\n    steps")).first
  end

  def test_checks_the_jobs_of_a_workflow_that_releases_nothing_yet
    text = RIGHT[/.*?(?=  release:)/m]

    assert_equal 0, linted(text).first
    assert_problem "8:9: the job test checks out the commit you push, not Cutter's: #{REF}",
                   text.sub(/        with:\n          ref: .*\n/, "")
  end

  def test_passes_over_a_step_that_somebody_left_empty
    assert_equal 0, linted(RIGHT.sub("      - run: bin/test\n", "      -\n")).first
  end

  def test_finds_two_releases_of_cutter
    assert_problem "16:5: pins Cutter at v2.9.0, where your other jobs pin v3.0.0: give all of them one release",
                   RIGHT.sub("release.yml@v3.0.0", "release.yml@v2.9.0")
  end

  def test_finds_another_release_of_cutter_in_another_workflow
    add(".github/workflows/z.yml" => "jobs:\n  cop:\n    uses: setdef/cutter/.github/workflows/build-cop.yml@v2.9.0\n")

    assert_match(%r{\A\.github/workflows/z\.yml:3:5: pins Cutter at v2\.9\.0}, linted(RIGHT).last)
  end

  def test_leaves_a_workflow_without_cutters_jobs_alone
    assert_equal [0, "No problems in CHANGELOG.md.\n"],
                 linted("on: push\njobs: {test: {steps: [{uses: actions/checkout@v7}]}}\n")
  end

  private

  def linted(text)
    add(NAME => text)
    lint.first(2)
  end

  def assert_problem(problem, text)
    assert_equal [1, "#{NAME}:#{problem}\n1 problem in 1 file.\n"], linted(text)
  end
end
