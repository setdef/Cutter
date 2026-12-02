# frozen_string_literal: true

require "test_helper"
require "yaml"

class BuildCopWorkflowTest < Minitest::Test
  JOBS = YAML.safe_load_file(File.expand_path("../../.github/workflows/build-cop.yml", __dir__)).fetch("jobs").freeze

  def test_the_watch_job_asks_for_only_what_it_uses
    assert_equal({ "actions" => "write", "contents" => "read" }, JOBS.fetch("watch").fetch("permissions"))
  end

  def test_the_build_cop_job_takes_the_permissions_its_caller_grants
    refute JOBS.fetch("build-cop").key?("permissions")
  end
end
