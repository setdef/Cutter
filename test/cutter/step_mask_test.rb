# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/step"

class StepMaskTest < Minitest::Test
  class OutRecording
    attr_reader :calls

    def initialize = @calls = []

    def puts(line) = @calls << [:puts, line]

    def flush = @calls << [:flush]
  end

  def test_writes_the_mask_workflow_command_to_its_output
    assert_equal "::add-mask::ghs_secret\n", masked("ghs_secret")
  end

  def test_writes_the_value_as_github_decodes_it_in_a_workflow_command
    assert_equal "::add-mask::100%25%0D%0A%25\n", masked("100%\r\n%")
  end

  def test_flushes_the_command_so_that_it_reaches_the_runner_before_the_next_write
    out = OutRecording.new

    Cutter::Step.new({}, out).mask("ghs_secret")

    assert_equal [[:puts, "::add-mask::ghs_secret"], [:flush]], out.calls
  end

  private

  def masked(value)
    StringIO.new.tap { Cutter::Step.new({}, it).mask(value) }.string
  end
end
