# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowDefaultBranchTest < Minitest::Test
  RELEASE = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
                .fetch("jobs").fetch("release").fetch("steps").find { it["name"] == "Release" }

  def test_hands_the_default_branchs_name_from_the_event_to_the_release_step
    assert_equal "${{ github.event.repository.default_branch }}", RELEASE.fetch("env").fetch("CUTTER_DEFAULT_BRANCH")
  end
end
