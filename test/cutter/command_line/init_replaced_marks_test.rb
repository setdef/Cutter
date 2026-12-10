# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

class InitReplacedMarksTest < InitReplacedTestCase
  def test_keeps_the_mark_prereleases_of_the_file_it_writes_over
    add(SETTINGS => "mark-prereleases: false\n")

    assert_equal [0, "#{SCHEMA}mark-prereleases: false\n"], init("--force").values_at(0, 3)
  end
end
