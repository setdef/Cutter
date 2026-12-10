# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitBuildTest < Minitest::Test
  # Tags whose version has a hyphen and more after its three numbers, as a
  # project's whose version comes from a declared line.
  TAGS = %w[4.1.0-1 v4.1.0-dev-0000000001 invoice/4.1.0-preview2-0000000003].freeze

  def test_recognizes_the_record_of_a_tag_with_a_build_number
    commits = TAGS.map { Cutter::CutterCommit.new(Cutter::CutterCommit.record(it).to_s) }

    assert_equal [TAGS, %w[4.1.0-1 4.1.0-dev-0000000001 4.1.0-preview2-0000000003]],
                 [commits.map(&:recorded_tag), commits.map(&:recorded_version)]
  end

  def test_refuses_to_revert_the_record_of_a_tag_with_a_build_number
    assert_equal "it is the commit that records a release in the changelog",
                 Cutter::CutterCommit.record("4.1.0-1").refusal
  end
end
