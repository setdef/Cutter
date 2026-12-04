# frozen_string_literal: true

require "test_helper"
require "cutter/yaml_tree"

class YamlTreeTest < Minitest::Test
  PROBLEM = ->(text) { Cutter::YamlTree.new(Psych.parse_stream(text)).problem }

  def test_refuses_an_alias
    assert_equal "it has an alias at line 2, column 8, and Cutter reads none", PROBLEM.call("title: &t A\nlabel: *t\n")
  end

  def test_refuses_any_tag
    values = ["!ruby/string A", "!secret A", "! A", "!!binary QQ==", "!!str 1", "!!bool true", "!!float A",
              "!!str {a: 1}", "!!map [a]"]

    assert_equal ["it has a tag at line 1, column 8, and Cutter reads none"] * values.size,
                 values.map { "title: #{it}\n" }.map(&PROBLEM)
  end

  def test_refuses_nesting_deeper_than_any_setting_without_running_out_of_stack
    assert_equal "it nests mappings and lists more than 16 deep at line 1, column 17",
                 PROBLEM.call("#{'[' * 10_000}#{']' * 10_000}\n")
  end

  def test_reads_nesting_as_deep_as_its_limit
    assert_nil PROBLEM.call("#{'[' * 15}#{']' * 15}\n")
  end
end
