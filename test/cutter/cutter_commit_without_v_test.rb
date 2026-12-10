# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitWithoutVTest < Minitest::Test
  def test_recognizes_the_subject_it_writes_for_a_tag_without_the_v
    subjects = %w[0.4.0 invoice-11.3.0].map { Cutter::CutterCommit.record(it).to_s }

    assert_equal(%w[0.4.0 11.3.0], subjects.map { Cutter::CutterCommit.new(it).recorded_version })
  end

  def test_gives_the_tag_without_the_v_whose_release_it_records
    assert_equal "invoice/0.4.0", Cutter::CutterCommit.record("invoice/0.4.0").recorded_tag
  end
end
