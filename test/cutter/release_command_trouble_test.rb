# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandTroubleTest < ReleaseCommandTestCase
  def test_tags_with_the_apps_token_what_github_refuses_the_runs
    held(differing: true, app: true)
    release

    assert_equal [:app], github.created.map(&:token)
  end

  def test_files_an_issue_when_github_refuses_the_tag_and_there_is_no_app
    held(differing: true)

    assert_equal 0, release
    assert_empty github.published
    assert_equal 1, tracker.changes.size
  end
end
