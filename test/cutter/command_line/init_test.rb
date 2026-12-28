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

  def test_writes_nothing_with_dry_run_and_shows_both_files
    _, out, _, written = init("-n")

    assert_equal [nil, nil], [written, cop]
    assert_includes out, "Would write .config/cutter.yml:\n\n  # yaml-language-server"
    assert_includes out, "Next, run cutter init without --dry-run to write them.\n"
  end

  def test_answers_in_json
    assert_equal({ "written" => [".config/cutter.yml", ".github/workflows/build-cop.yml"], "kept" => [],
                   "workflow" => nil, "jobs" => JOBS }, JSON.parse(init("--json")[1]))
  end

  def test_leaves_out_what_to_do_next_with_quiet
    refute_includes init("-q")[1], "Next"
  end

  def test_writes_the_changelog_of_one_project_whose_changelog_is_in_a_folder
    remove("CHANGELOG.md")
    add("docs/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}changelog: \"docs/CHANGELOG.md\"\n", init.last
  end

  def test_reads_only_the_changelogs_git_tracks
    add(".gitignore" => "vendor/\n", "vendor/gem/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_takes_a_plain_version_tag_as_one_projects
    tag("v0.1.0", "latest")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_runs_from_a_folder_of_the_repository
    add("lib/invoice.rb" => "")

    assert_equal "#{SCHEMA}{}\n", init_in("lib").last
  end

  def test_refuses_a_folder_in_no_repository
    Dir.mktmpdir do |folder|
      assert_equal [2, "", "cutter: no git repository at #{folder}; run cutter init in one, or name one with -C DIR\n"],
                   cutter("init", "-C", folder)
    end
  end

  def test_refuses_an_operand
    assert_equal [2, "", "cutter: init takes no FILE; name your workflow with --workflow FILE\n", nil],
                 init("cutter.yml")
  end

  def test_refuses_the_format_of_a_github_job
    assert_equal [2, "", "cutter: init writes text or json, not github\n", nil], init("--format", "github")
  end
end
