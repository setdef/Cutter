# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopRerunTest < BuildCopTestCase
  LINT = Cutter::BuildCop::RedJob.new("lint", runner: true)

  def initialize(name)
    super
    hold(runs: [ci_run(2, BROKE, "failure"), ci_run(1, PASSED, "success")], jobs: { 2 => [TEST, LINT] })
  end

  def test_runs_the_failed_jobs_of_a_run_on_its_first_attempt_again
    assert_equal ["rerun", "", "2", false], [*outputs, decision.stops?]
  end

  def test_is_no_more_right_beside_another_step
    assert_same decision, decision.beside(nil)
  end

  def test_names_the_jobs_it_runs_again
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. A failed job could be flaky, so the build cop runs its " \
                 "failed jobs again, once: test and lint.", decision.summary
  end

  def test_runs_them_again_even_when_none_got_a_runner
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", runner: false)] })

    assert_equal "rerun", decision.action
  end

  def test_asks_only_for_the_red_jobs
    decision.summary

    assert_equal [:red_jobs], github.requests
  end

  def test_names_a_job_as_the_text_it_is_in_markdown
    named("*a* `b` [c](http://example.com) <d> &e | ~f~ #1 @g :h: i_j\\k")

    assert_equal "once: \\*a\\* \\`b\\` \\[c\\](http\\://example.com) \\<d\\> \\&e \\| \\~f\\~ \\#1 \\@g " \
                 "\\:h\\: i\\_j\\\\k.", decision.summary[/once: .*/]
  end

  def test_names_a_job_that_spans_lines_on_one_line
    named("lint\n# Heading\r\n- item")

    assert_equal "once: lint \\# Heading - item.", decision.summary[/once: .*/]
  end

  private

  def named(name) = hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new(name, runner: true)] })
end
