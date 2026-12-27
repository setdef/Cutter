# frozen_string_literal: true

require "test_helper"
require "support/recipe_call_tests"
require "support/recipe_job_tests"

class HomebrewWorkflowTest < Minitest::Test
  include RecipeCallTests
  include RecipeJobTests

  NAME = "homebrew"
  MANAGER = "Homebrew"
  KEY = "tap-key"
  RECIPE = "formula"

  def test_files_issues_and_runs_the_homebrew_of_githubs_runner
    assert_equal ["true", "/home/linuxbrew/.linuxbrew/bin/brew", "/home/linuxbrew/.linuxbrew/Homebrew/Library/Taps"],
                 publish.fetch("env").values_at("CUTTER_ISSUES", "CUTTER_BREW", "CUTTER_TAPS")
  end

  def test_keeps_the_job_from_the_projects_caches
    assert_equal "none", job.fetch("cache-mode")
  end
end
