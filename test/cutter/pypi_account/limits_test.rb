# frozen_string_literal: true

require "test_helper"
require "support/pypi_connect_test_case"

class PyPIAccountLimitsTest < PyPIConnectTestCase
  def test_takes_one_new_project_at_a_time_and_says_what_to_do_for_the_next
    pypi_has("listed")
    pypi_lacks("second")
    run = connect("acme-invoice", "listed", "second")

    assert_equal [1, 2], [run.status, run.err.scan("Press Enter").size]
    assert_includes run.out, "second: not set up: release acme-invoice first, which makes room for it, then run " \
                             "cutter connect pypi again\n"
  end

  def test_says_that_a_job_can_turn_the_run_red
    cloned(".github/workflows/ci.yml" => JOB.sub("    continue-on-error: true\n", ""))

    assert_includes connect("-n").out, "The job in .github/workflows/ci.yml has no continue-on-error."
  end

  def test_says_what_pypi_answered
    pypi_says(503, "Down")

    assert_equal "cutter: PyPI answered 503 to GET /simple/acme-invoice/", connect.end
  end

  def test_says_that_the_clone_has_no_such_job
    cloned(".github/workflows/ci.yml" => "jobs:\n  test:\n    steps: none\n")

    assert_equal "cutter: no workflow in .github/workflows calls Cutter's pypi action; add the job that does, and " \
                 "run this again", connect.end
  end
end
