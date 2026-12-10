# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

class InitReplacedTagsTest < InitReplacedTestCase
  def test_keeps_the_tags_without_the_v_of_the_file_it_writes_over
    add(SETTINGS => "tags-without-v: true\n")

    assert_equal [0, "#{SCHEMA}tags-without-v: true\n"], init("--force").values_at(0, 3)
  end
end
