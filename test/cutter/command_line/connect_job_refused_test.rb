# frozen_string_literal: true

require "test_helper"
require "support/connect_test_case"

class ConnectJobRefusedTest < ConnectTestCase
  CI = ".github/workflows/ci.yml"

  def test_says_to_add_the_job_when_no_workflow_calls_cutters
    assert_equal "no workflow in .github/workflows calls Cutter's canned.yml; add the job that does, and run this " \
                 "again",
                 refusal({ CI => "jobs:\n  test:\n    runs-on: ubuntu-24.04\n  odd: 3\n" })
  end

  def test_reads_a_job_that_a_yaml_alias_gives
    other = "#{WORKFLOW.sub('canned:', 'canned: &canned')}  again: *canned\n"

    project({ CI => other }) { assert_equal "ci.yml", it.job("canned.yml").workflow }
  end

  def test_refuses_jobs_that_a_channel_tells_apart
    assert_match(%r{\A2 jobs that differ .* in \.github/workflows/ci\.yml and \.github/workflows/other\.yml;},
                 refusal({ CI => WORKFLOW, ".github/workflows/other.yml" => WORKFLOW }))
  end

  def test_refuses_jobs_that_pass_inputs_that_differ
    other = "#{WORKFLOW}    with:\n      tap: acme/homebrew-other\n"

    assert_match(/\A2 jobs that differ in their workflow, environment, inputs, or secrets/,
                 refusal({ CI => WORKFLOW, ".github/workflows/other.yml" => other }))
  end

  def test_refuses_an_environment_that_only_a_run_knows
    assert_match(/\Athe environment that .* gives Cutter's canned\.yml is an expression/,
                 refusal({ CI => "#{WORKFLOW}    with:\n      environment: ${{ vars.PLACE }}\n" }))
  end

  def test_says_which_command_reads_a_workflow_it_cant
    assert_match(/; cutter connect reads each workflow that names Cutter's for the job that publishes\z/,
                 refusal({ CI => "#{WORKFLOW}  - broken" }))
  end

  private

  def refusal(files)
    project(files) { |found| assert_raises(Cutter::CommandLine::Refusal) { found.job("canned.yml") } }.message
  end
end
