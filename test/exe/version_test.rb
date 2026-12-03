# frozen_string_literal: true

require "test_helper"
require "json"
require "tmpdir"
require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/step_environment"

class VersionExecutableTest < Minitest::Test
  EXE = File.expand_path("../../exe/version", __dir__)

  def test_names_the_version_a_push_to_trunk_would_release_as
    run_version

    assert_equal [0, "commit=#{StepEnvironment::SHA}\nversion=0.4.0\ntag=v0.4.0\n"], [@status, @outputs]
  end

  def test_records_the_tag_for_the_release_job
    run_version

    assert_equal ["v0.4.0"], @record.fetch("tags")
  end

  def test_reads_the_token_from_standard_input_alone
    run_version

    assert_equal ["Bearer secret-token"], @requests.map { it.headers["authorization"] }.uniq
  end

  private

  def run_version
    GitHubStandIn.open do |stand_in|
      CannedRelease.new(stand_in).history
      Dir.mktmpdir do |folder|
        record = File.join(folder, "version.json")
        execute(stand_in.url, record)
        @record = JSON.parse(File.read(record))
      end
      @requests = stand_in.requests
    end
  end

  def execute(url, record)
    variables = { "GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "from-environment", "GITHUB_REF_TYPE" => "branch",
                  "GITHUB_REF_NAME" => "trunk", "CUTTER_VERSION_RECORD" => record,
                  "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}" }
    StepEnvironment.open(variables) do |env|
      _, _, status = ChildRuby.capture(env, EXE, stdin_data: "secret-token")
      @status = status.exitstatus
      @outputs = File.read(env.fetch("GITHUB_OUTPUT"))
    end
  end
end
