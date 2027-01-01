# frozen_string_literal: true

require "test_helper"
require "yaml"

class PyPIActionTest < Minitest::Test
  ACTION = YAML.safe_load_file(File.expand_path("../../pypi/action.yml", __dir__)).freeze
  STEPS = ACTION.fetch("runs").fetch("steps").to_h { [it.fetch("name"), it] }.freeze
  PUBLISH = STEPS.fetch("Publish to PyPI")

  def test_takes_the_releases_and_the_artifact_which_a_caller_must_give
    assert_equal({ "releases" => true, "artifact" => true }, ACTION.fetch("inputs").transform_values { it["required"] })
  end

  def test_fails_for_no_download_in_a_run_for_a_branch
    downloads = STEPS.values_at("Install Ruby", "Install uv", "Download the wheels",
                                "Tell a failed download from an artifact that the run didn't upload")

    assert_equal(["${{ github.ref_type == 'branch' }}", true, true, true], downloads.map { it["continue-on-error"] })
  end

  def test_hands_both_tokens_to_ruby_on_standard_input_and_out_of_its_environment
    assert_equal "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$ACTIONS_ID_TOKEN_REQUEST_TOKEN\" | " \
                 "env -u CUTTER_GITHUB_TOKEN -u ACTIONS_ID_TOKEN_REQUEST_TOKEN " \
                 "ruby \"$GITHUB_ACTION_PATH/../exe/pypi\"", PUBLISH.fetch("run")
  end

  def test_uploads_to_pypi_and_files_issues
    assert_equal ["https://pypi.org", "https://upload.pypi.org/legacy/", "true"],
                 PUBLISH.fetch("env").values_at("CUTTER_PYPI_URL", "CUTTER_PYPI_UPLOAD_URL", "CUTTER_ISSUES")
  end
end
