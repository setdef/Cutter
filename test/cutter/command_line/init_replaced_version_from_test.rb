# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

class InitReplacedVersionFromTest < InitReplacedTestCase
  def test_keeps_the_declared_line_of_the_file_it_writes_over
    line = "version-from:\n  path: \"VERSION\"\n  before: \"\"\n  after: \"\"\n"
    add(SETTINGS => line)

    assert_equal [0, "#{SCHEMA}#{line}"], init("--force").values_at(0, 3)
  end
end
