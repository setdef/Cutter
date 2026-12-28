# frozen_string_literal: true

require "test_helper"
require "support/recipe_call_tests"
require "support/recipe_job_tests"

class ScoopWorkflowTest < Minitest::Test
  include RecipeCallTests
  include RecipeJobTests

  NAME = "scoop"
  MANAGER = "Scoop"
  KEY = "bucket-key"
  RECIPE = "manifest"

  def test_files_issues_and_checks_with_the_pwsh_of_githubs_runner
    assert_equal ["true", "/usr/bin/pwsh", "${{ runner.temp }}/cutter-scoop"],
                 publish.fetch("env").values_at("CUTTER_ISSUES", "CUTTER_PWSH", "CUTTER_SCOOP")
  end
end
