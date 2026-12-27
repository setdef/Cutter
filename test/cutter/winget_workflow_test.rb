# frozen_string_literal: true

require "test_helper"
require "yaml"

class WinGetWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/winget.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  JOB = WORKFLOW.dig("jobs", "winget")
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }.freeze
  PROPOSE = STEPS.fetch("Propose to WinGet")

  def test_starts_without_the_token_so_that_the_job_can_say_so
    assert_equal [true, false],
                 [CALL.dig("inputs", "releases", "required"), CALL.dig("secrets", "account-token", "required")]
  end

  def test_runs_on_windows_with_the_bash_that_cutters_scripts_need
    assert_equal %w[windows-2025 bash], [JOB.fetch("runs-on"), JOB.dig("defaults", "run", "shell")]
  end

  def test_asks_for_no_permission_but_to_read_and_to_file_issues
    assert_equal({ "contents" => "read", "issues" => "write" }, JOB.fetch("permissions"))
  end

  def test_hands_both_tokens_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_ACCOUNT_TOKEN\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u CUTTER_ACCOUNT_TOKEN ruby cutter/exe/winget", PROPOSE.fetch("run")
  end

  def test_reads_zip_with_the_tar_of_windows_and_files_issues
    assert_equal ["C:\\Windows\\System32\\tar.exe", "true"],
                 PROPOSE.fetch("env").values_at("CUTTER_TAR", "CUTTER_ISSUES")
  end

  def test_fails_no_run_for_a_branch_for_a_download
    downloads = STEPS.values_at("Check out Cutter at the commit the caller pinned", "Install Ruby", "Install WinGet")

    assert_equal(["${{ github.ref_type == 'branch' }}", "${{ github.ref_type == 'branch' }}", true],
                 downloads.map { it["continue-on-error"] })
  end
end
