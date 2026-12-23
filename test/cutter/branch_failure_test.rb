# frozen_string_literal: true

require "test_helper"
require "cutter/branch_failure"

class BranchFailureTest < Minitest::Test
  def test_describes_no_error_of_another_kind
    raise ArgumentError
  rescue ArgumentError
    assert_raises(TypeError) { Cutter::BranchFailure.new("trunk").caught }
  end
end
