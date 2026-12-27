# frozen_string_literal: true

require "test_helper"
require "yaml"

class HomebrewWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/homebrew.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  STEPS = WORKFLOW.dig("jobs", "homebrew", "steps").to_h { [it["name"], it] }.freeze
  PUBLISH = STEPS.fetch("Publish to Homebrew")

  def test_takes_the_releases_and_the_key_which_a_caller_must_give
    assert_equal [true, true], [CALL.dig("inputs", "releases", "required"), CALL.dig("secrets", "tap-key", "required")]
  end

  def test_files_issues_and_runs_the_homebrew_of_githubs_runner
    assert_equal ["true", "/home/linuxbrew/.linuxbrew/bin/brew", "/home/linuxbrew/.linuxbrew/Homebrew/Library/Taps"],
                 PUBLISH.fetch("env").values_at("CUTTER_ISSUES", "CUTTER_BREW", "CUTTER_TAPS")
  end

  def test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_leaves_no_shell_that_has_them
    assert_equal "exec env -u CUTTER_GITHUB_TOKEN -u CUTTER_TAP_KEY ruby cutter/exe/homebrew " \
                 "< <(printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_TAP_KEY\")", PUBLISH.fetch("run")
  end

  def test_keeps_the_job_from_the_projects_caches
    assert_equal "none", WORKFLOW.dig("jobs", "homebrew", "cache-mode")
  end

  def test_fails_no_run_for_a_branch_for_a_download_of_cutter_or_its_ruby
    downloads = STEPS.values_at("Check out Cutter at the commit the caller pinned", "Install Ruby")

    assert_equal(["${{ github.ref_type == 'branch' }}"], downloads.map { it["continue-on-error"] }.uniq)
  end

  def test_says_what_to_run_again_when_either_is_missing
    left = STEPS.fetch("Leave the formula to a person")

    assert_equal "steps.ruby.outcome != 'success'", left.fetch("if")
    assert_includes left.fetch("run"), "run the homebrew job of this run again"
  end
end
