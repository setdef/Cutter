# frozen_string_literal: true

require "test_helper"
require "cutter/no_artifact"

class NoArtifactTest < Minitest::Test
  def test_has_no_problem
    assert_nil Cutter::NoArtifact.new.problem
  end

  def test_has_no_files
    assert_empty Cutter::NoArtifact.new.assets
  end
end
