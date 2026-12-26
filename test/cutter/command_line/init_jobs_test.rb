# frozen_string_literal: true

require "json"
require "test_helper"
require "tmpdir"
require "support/init_workflows_test_case"

class InitJobsTest < InitWorkflowsTestCase
  def test_says_to_add_jobs_pinned_at_the_commit_of_cutter_it_was_built_from
    assert_includes init[1], JOBS
  end

  def test_says_to_add_jobs_pinned_at_the_tag_of_the_release_it_is
    built(Cutter::CommandLine::Build.new(version: "0.9.0", commit: PIN))

    assert_includes init[1], JOBS.gsub("#{PIN} # unreleased", "v0.9.0")
  end

  def test_says_where_the_jobs_are_documented_without_a_commit
    Dir.mktmpdir do |folder|
      built(Cutter::CommandLine::Build.new(folder))

      assert_equal ["Wrote .config/cutter.yml.\n\nAdd the version and release jobs to your CI workflow, as " \
                    "https://github.com/setdef/Cutter/blob/trunk/docs/getting-started.md shows.\n\n" \
                    "#{JOBS[/Next.*\n/]}", "{}\n"],
                   init.values_at(1, 3)
    end
  end

  def test_says_to_add_no_job_when_a_workflow_calls_cutter
    workflow("build-cop.yml", BUILD_COP)

    refute_includes init[1], "Add "
  end

  def test_gives_the_jobs_in_json
    assert_equal JOBS[/  version:.*issues: write\n/m], JSON.parse(init("--json")[1])["add"]
  end

  def test_gives_no_jobs_in_json_when_a_workflow_calls_cutter
    workflow("build-cop.yml", BUILD_COP)

    assert_nil JSON.parse(init("--json")[1])["add"]
  end
end
