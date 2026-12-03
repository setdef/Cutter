# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientPublishNoFilesTest < ClientTestCase
  def setup
    super
    publish_no_files
  end

  def test_makes_a_draft
    assert_equal "POST #{REPO}/releases", request(0).line
  end

  def test_publishes_the_draft_with_no_upload
    assert_equal "PATCH #{REPO}/releases/5", request(1).line
  end
end
