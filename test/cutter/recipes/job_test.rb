# frozen_string_literal: true

require "test_helper"
require "support/homebrew_job_run"

class RecipesJobTest < Minitest::Test
  def test_publishes_to_the_usual_repository_of_the_projects_owner
    ran = HomebrewJobRun.run

    assert_equal [0, "Published invoice 1.3.0 to Homebrew, in acme/homebrew-tap.\n"], ran.ended
    assert_includes ran.formula, "/v1.3.0/invoice-arm64-darwin.tar.gz"
  end

  def test_publishes_to_the_repository_that_the_caller_names
    output = HomebrewJobRun.run({ "CUTTER_TAP" => "acme/homebrew-tools" }).output

    assert_includes output, "GitHub shows this job no repository acme/homebrew-tools"
  end

  def test_previews_for_a_run_that_released_nothing
    ran = HomebrewJobRun.run({ "CUTTER_RELEASES" => "{}", "CUTTER_ARTIFACT" => "release" })

    assert_includes ran.summary, "Cutter can't tell what it would publish to Homebrew, in acme/homebrew-tap"
  end
end
