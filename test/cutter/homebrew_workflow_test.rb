# frozen_string_literal: true

require "test_helper"
require "support/recipe_call_tests"
require "support/recipe_job_tests"

class HomebrewWorkflowTest < Minitest::Test
  include RecipeCallTests
  include RecipeJobTests

  NAME = "homebrew"
  MANAGER = "Homebrew"
  PUSHES = "push"
  RECIPE = "formula"

  def test_runs_the_homebrew_of_githubs_runner
    assert_equal ["/home/linuxbrew/.linuxbrew/bin/brew", "/home/linuxbrew/.linuxbrew/Homebrew/Library/Taps"],
                 checks.fetch("steps").last.fetch("env").values_at("CUTTER_BREW", "CUTTER_TAPS")
  end

  def test_gives_the_job_that_runs_homebrew_no_key_no_environment_and_no_right_to_write
    refute_match(/app-|secrets\./, YAML.dump(checks))
    assert_equal [nil, { "contents" => "read" }, "none"], checks.values_at("environment", "permissions", "cache-mode")
  end

  def test_runs_no_homebrew_in_the_job_with_the_key
    refute_includes YAML.dump(job), "linuxbrew"
  end

  def test_hands_what_the_check_found_to_the_push
    assert_equal ["${{ steps.check.outputs.checked }}", "${{ needs.check.outputs.checked }}", "true"],
                 [checks.dig("outputs", "checked"), *publish.fetch("env").values_at("CUTTER_CHECKED", "CUTTER_ISSUES")]
  end

  private

  def checks = workflow.dig("jobs", "check")
end
