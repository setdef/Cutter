# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitPrereleaseTest < Minitest::Test
  # Tags of pre-releases toward a major version, with and without the v,
  # and of a package.
  TAGS = %w[v2.0.0-beta.1 2.0.0-beta.10 invoice/v2.0.0-beta.2].freeze

  def test_recognizes_the_version_commit_of_a_pre_release
    assert_equal TAGS, Cutter::CutterCommit.new(Cutter::CutterCommit.version(TAGS).to_s).written_tags
  end

  def test_recognizes_the_record_of_a_tag_with_a_prerelease_part
    commits = TAGS.map { Cutter::CutterCommit.new(Cutter::CutterCommit.record(it).to_s) }

    assert_equal [TAGS, %w[2.0.0-beta.1 2.0.0-beta.10 2.0.0-beta.2]],
                 [commits.map(&:recorded_tag), commits.map(&:recorded_version)]
  end

  def test_refuses_to_revert_the_version_commit_of_a_pre_release
    assert_match(/\Ait is the commit that writes a version into the version files/,
                 Cutter::CutterCommit.version(["v2.0.0-beta.1"]).refusal)
  end
end
