# frozen_string_literal: true

require "support/release_command_test_case"

class ReleaseCommandTagTestCase < ReleaseCommandTestCase
  TAG = { "GITHUB_REF" => "refs/tags/v1.0.0", "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v1.0.0",
          "GITHUB_SHA" => PREPARED }.freeze
  FIRST = "## [Unreleased]\n\n## [1.0.0] - 2027-01-15\n\n### Changed\n\n- It is stable.\n"

  private

  def first(files: { ["CHANGELOG.md", PREPARED] => FIRST }, **state)
    held(files:, tags: { "v0.3.2" => RELEASED, "v1.0.0" => PREPARED },
         tag_commits: { "v1.0.0" => PREPARED }, **state)
  end

  def tagged(run = {}) = release({ **TAG, **run }, note: nil)
end
