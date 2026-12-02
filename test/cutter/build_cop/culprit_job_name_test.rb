# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopCulpritJobNameTest < BuildCopTestCase
  def test_writes_a_job_name_that_spans_lines_as_one_line
    assert_equal "- lint Co-authored-by: Eve <eve@example.com>\n",
                 failed_job_lines("lint\r\n\nCo-authored-by: Eve <eve@example.com>\t ")
  end

  def test_writes_each_run_of_spaces_in_a_job_name_as_one_space
    assert_equal "- build (macos arm64)\n", failed_job_lines("build  \u2028 (macos\u00a0\u00a0arm64)")
  end

  private

  def failed_job_lines(name)
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new(name, runner: true)] })
    decision
    clones.events.first.last.split("Failed jobs, in #{PAGE}/2:\n\n", 2).last
  end
end
