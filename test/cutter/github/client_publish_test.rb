# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientPublishTest < ClientTestCase
  def setup
    super
    publish("invoice 0.4.0.gem", "gem bytes")
  end

  def test_creates_a_draft_of_the_existing_tag_with_no_target_commit
    assert_equal({ "tag_name" => "v0.4.0", "name" => "Invoice 0.4.0", "body" => "### Added\n\n- Reads CSV.\n",
                   "draft" => true, "prerelease" => false }, request(0).json)
  end

  def test_uploads_each_file_to_the_draft_under_its_name
    assert_equal "POST /uploads/5?name=invoice+0.4.0.gem", request(1).line
  end

  def test_uploads_each_files_bytes_as_they_are
    assert_equal "gem bytes", request(1).body
  end

  def test_uploads_each_file_with_the_token_and_the_api_version
    assert_equal ["Bearer secret-token", "application/vnd.github+json", "2022-11-28"],
                 request(1).headers.values_at("authorization", "accept", "x-github-api-version")
  end

  def test_uploads_each_file_as_bytes_of_no_particular_type
    assert_equal "application/octet-stream", request(1).headers["content-type"]
  end

  def test_uploads_what_the_block_returns_after_the_files
    assert_equal "POST /uploads/5?name=SHA256SUMS", request(2).line
  end

  def test_uploads_what_the_block_returns_as_the_content_of_the_file
    assert_equal "invoice 0.4.0.gem\n", request(2).body
  end

  def test_publishes_the_draft_once_its_files_are_up
    assert_equal "PATCH #{REPO}/releases/5", request(3).line
  end

  def test_publishes_by_turning_the_draft_into_the_latest_release
    assert_equal({ "draft" => false, "make_latest" => "true" }, request(3).json)
  end
end
