# frozen_string_literal: true

require "test_helper"
require "cutter/releases_output"

class ReleasesOutputTest < Minitest::Test
  def test_reads_the_tag_of_each_release
    text = '{"invoice/":{"tag":"invoice/v1.2.0","version":"1.2.0"},"receipt/":{"tag":"receipt/v2.0.1"}}'

    assert_equal %w[invoice/v1.2.0 receipt/v2.0.1], Cutter::ReleasesOutput.new(text).tags
  end

  def test_reads_no_tag_of_a_run_that_published_nothing
    assert_empty Cutter::ReleasesOutput.new("{}").tags
  end

  def test_refuses_what_is_no_object_of_releases_with_tags
    ['[{"tag":"v1.2.0"}]', '"v1.2.0"', '{"":"v1.2.0"}', '{"":{"tag":1}}', '{"":{}}', "", "not json"].each do |text|
      assert_raises(ArgumentError, text) { Cutter::ReleasesOutput.new(text) }
    end
  end
end
