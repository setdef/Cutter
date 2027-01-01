# frozen_string_literal: true

require "test_helper"
require "cutter/releases_output"
require "support/npm_run"

class NpmExeTest < Minitest::Test
  RUN = NpmRun.run
  SECRETS = %w[run-token request-token id.token npm.token].freeze

  def test_publishes_the_package_of_the_release_and_succeeds
    assert_equal [0, "Published invoice 0.4.0 to npm.\n", ["publish", "invoice.tgz", "--tag", "latest"]],
                 [RUN.status, RUN.summary, RUN.asked[1..4].map { File.basename(it) }]
  end

  def test_gives_npm_the_request_token_from_standard_input
    assert_equal "request-token", RUN.asked.first
  end

  def test_never_writes_a_token_but_to_mask_it
    written = RUN.output.lines.reject { it.start_with?("::add-mask::") }.join

    assert_empty(SECRETS.select { written.include?(it) })
  end

  def test_shows_what_it_would_publish_in_a_run_that_released_nothing
    assert_equal [0, "Cutter would publish invoice 0.4.0 to npm, with the tag latest.\n"],
                 NpmRun.run({ "CUTTER_RELEASES" => "{}" }).ended
  end

  def test_says_that_node_is_missing
    assert_includes NpmRun.run({ "CUTTER_NODE" => "failure" }).out,
                    "::warning::Cutter can't publish v0.4.0 to npm: Node.js, which npm runs on, could not be downloaded"
  end

  def test_publishes_nothing_of_a_download_that_failed_partway
    assert_equal [0, []], NpmRun.run({ "CUTTER_ARTIFACT_DOWNLOAD" => "failure" }).published
  end

  def test_gives_the_failed_download_as_the_reason
    assert_includes NpmRun.run({ "CUTTER_ARTIFACT_DOWNLOAD" => "failure" }).out,
                    "::warning::Cutter can't publish v0.4.0 to npm: the artifact npm-packages could not be " \
                    "downloaded from this run"
  end

  def test_says_that_it_couldnt_download_what_it_would_publish
    run = NpmRun.run({ "CUTTER_ARTIFACT_DOWNLOAD" => "failure", "CUTTER_RELEASES" => "{}" })

    assert_includes run.output, "Cutter can't tell what it would publish to npm: the artifact npm-packages could not " \
                                "be downloaded from this run"
  end

  def test_warns_of_a_releases_input_it_cant_read_and_succeeds
    assert_equal [0, "::warning::#{Cutter::ReleasesOutput::UNREAD}\n"],
                 NpmRun.run({ "CUTTER_RELEASES" => "[]" }).to_h.values_at(:status, :out)
  end
end
