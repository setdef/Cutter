# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientArtifactTest < ClientTestCase
  def test_knows_that_the_run_uploaded_an_artifact
    canned.artifacts("release", 1)

    assert client.artifact_uploaded?("release")
  end

  def test_knows_that_the_run_uploaded_no_artifact
    canned.artifacts("release", 0)

    refute client.artifact_uploaded?("release")
  end
end
