# frozen_string_literal: true

require "test_helper"
require "support/version_commit_execution"

class ReleaseVersionCommitExecutableTest < Minitest::Test
  def test_pushes_the_version_into_the_declared_file_on_trunk
    assert_equal [0, VersionCommitExecution::OLD.sub("0.3.2", "0.4.0")],
                 VersionCommitExecution.run.to_h.values_at(:status, :file)
  end

  def test_commits_once_with_a_message_that_names_the_version
    subjects = VersionCommitExecution.run.log.map { it[/\A[^<]*/].strip }

    assert_equal ["chore: write v0.4.0 into the version files", "feat: change things"], subjects
  end

  def test_starts_the_workflow_on_trunk_and_tags_nothing
    lines = VersionCommitExecution.run.requests.map(&:line)

    assert_equal [true, false], [lines.include?("POST #{CannedRelease::REPO}/actions/workflows/ci.yml/dispatches"),
                                 lines.any? { it.end_with?("/git/tags") }]
  end

  def test_never_writes_the_token
    refute_includes VersionCommitExecution.run.out, VersionCommitExecution::TOKEN
  end
end
