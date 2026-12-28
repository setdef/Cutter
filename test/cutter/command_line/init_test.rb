# frozen_string_literal: true

require "test_helper"
require "json"
require "support/init_test_case"

class InitTest < InitTestCase
  def test_writes_the_settings_and_the_build_cop_and_shows_the_jobs
    status, out, err, written = init

    assert_equal [0, "", "#{SCHEMA}{}\n"], [status, err, written]
    assert_equal "Wrote .config/cutter.yml.\nWrote .github/workflows/build-cop.yml.\n\nAdd these jobs to the " \
                 "workflow that runs your tests:\n\n#{JOBS}\n#{NEXT}", out
  end

  def test_names_the_workflow_that_runs_the_tests_in_the_build_cop_and_beside_the_jobs
    workflow("test.yml", "name: Test\non: push\njobs:\n  test: {runs-on: x}\n  lint: {runs-on: x}\n")
    out = init[1]

    assert_match(/workflows: \[Test\]$.*workflow: test\.yml$/m, cop)
    assert_includes out, "Add these jobs to .github/workflows/test.yml, which runs your tests:\n"
    assert_includes out, "needs: [prepare, test, lint]\n"
  end

  def test_leaves_the_files_that_are_there_as_they_are
    add(SETTINGS => "trunk: main\n", ".github/workflows/build-cop.yml" => "on: push\n")
    _, out, _, written = init

    assert_equal ["trunk: main\n", "on: push\n"], [written, cop]
    assert_match(%r{\AKept \.config/cutter\.yml, which is there already\.\nKept \.github/workflows/build-cop\.yml, },
                 out)
  end

  def test_shows_only_the_job_that_is_missing
    workflow("test.yml", "on: push\njobs:\n  p: {uses: SetDef/cutter/.github/workflows/prepare.yml@v3.0.0}\n")
    out = init[1]

    assert_includes out, "Add this job to"
    refute_includes out, "prepare.yml@"
  end

  def test_shows_no_job_once_both_are_there
    workflow("test.yml", "on: push\njobs:\n  p: {uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0}\n  " \
                         "r: {uses: setdef/Cutter/.github/workflows/release.yml@v3.0.0}\n")

    refute_includes init[1], "Add "
  end

  def test_answers_in_json
    assert_equal({ "written" => [".config/cutter.yml", ".github/workflows/build-cop.yml"], "kept" => [],
                   "workflow" => nil, "jobs" => JOBS }, JSON.parse(init("--json")[1]))
  end

  def test_leaves_out_what_to_do_next_with_quiet
    refute_includes init("-q")[1], "Next"
  end
end
