# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/step"

class StepMaskTest < Minitest::Test
  def test_writes_the_mask_workflow_command_to_its_output
    assert_equal "::add-mask::ghs_secret\n", masked("ghs_secret")
  end

  def test_writes_the_value_as_github_decodes_it_in_a_workflow_command
    assert_equal "::add-mask::100%25%0D%0A%25\n", masked("100%\r\n%")
  end

  private

  def masked(value)
    StringIO.new.tap { Cutter::Step.new({}, it).mask(value) }.string
  end
end
