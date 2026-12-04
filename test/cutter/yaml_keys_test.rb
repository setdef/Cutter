# frozen_string_literal: true

require "test_helper"
require "cutter/yaml_tree"

class YamlKeysTest < Minitest::Test
  PROBLEM = ->(text) { Cutter::YamlTree.new(Psych.parse_stream(text)).problem }

  def test_refuses_a_key_given_twice
    assert_equal "it gives the key at line 2, column 1 twice", PROBLEM.call("title: A\n\"title\": B\n")
  end

  def test_refuses_two_keys_that_read_as_one_value
    assert_equal ["it gives the key at line 3, column 1 twice"] * 3,
                 ["a: 1\n~: 2\nnull: 3\n", "a: 1\n1: 2\n0o1: 3\n", "a: 1\nb: 2\n'b': 3\n"].map(&PROBLEM)
  end

  def test_reads_keys_that_yaml_1_1_read_as_one_value
    assert_equal [nil] * 3, ["yes: 1\non: 2\n", "1: 2\n\"1\": 3\n", "on: 1\ntrue: 2\n"].map(&PROBLEM)
  end

  def test_refuses_a_merge_key
    assert_equal ["it has a merge key << at line 2, column 1, and Cutter reads none"] * 2,
                 ["title: A\n<<: {title: B}\n", "title: A\n\"<<\": [{title: B}]\n"].map(&PROBLEM)
  end

  def test_refuses_a_key_that_is_a_list_or_a_mapping
    assert_equal ["it has a key at line 2, column 3 that is a list or a mapping, and Cutter reads none"] * 2,
                 ["title: A\n? [a]\n: 1\n", "title: A\n? {a: 1}\n: 1\n"].map(&PROBLEM)
  end
end
