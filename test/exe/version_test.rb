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
  # A run for trunk, its outputs, the record it wrote, and GitHub's requests.
  Ran = Data.define(:status, :outputs, :record, :requests)
  def self.ran(stand_in)
    CannedRelease.new(stand_in).history
    status, outputs, record = Dir.mktmpdir { execute(stand_in.url, File.join(it, "version.json")) }
    Ran.new(status, outputs, record, stand_in.requests)
  end

  def self.execute(url, record)
    variables = { "GITHUB_API_URL" => url, "CUTTER_GITHUB_TOKEN" => "from-environment", "GITHUB_REF_TYPE" => "branch",
                  "GITHUB_REF_NAME" => "trunk", "CUTTER_VERSION_RECORD" => record,
                  "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}" }
    StepEnvironment.open(variables) { written(it, record) }
  end

  def self.written(env, record)
    _, _, status = ChildRuby.capture(env, EXE, stdin_data: "secret-token")
    [status.exitstatus, File.read(env.fetch("GITHUB_OUTPUT")), JSON.parse(File.read(record))]
  end

  # One run serves every test, since it gives the same result each time.
  RUN = GitHubStandIn.open { ran(it) }

  def test_names_the_version_a_push_to_trunk_would_release_as
    assert_equal [0, "commit=#{StepEnvironment::SHA}\nversion=0.4.0\ntag=v0.4.0\nversions={\"\":\"0.4.0\"}\n"],
                 [RUN.status, RUN.outputs]
  end

  def test_records_the_tag_for_the_release_job
    assert_equal ["v0.4.0"], RUN.record.fetch("tags")
  end

  def test_reads_the_token_from_standard_input_alone
    assert_equal ["Bearer secret-token"], RUN.requests.map { it.headers["authorization"] }.uniq
  end
end
