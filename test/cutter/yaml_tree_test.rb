# frozen_string_literal: true

require "test_helper"
require "cutter/yaml_tree"

class YamlTreeTest < Minitest::Test
  def initialize(name)
    super
    @text = ""
  end

  def test_refuses_an_alias
    read("title: &t A\nlabel: *t\n")

    assert_equal "it has an alias at line 2, column 8, and Cutter reads none", problem
  end

  def test_refuses_a_tag_that_is_not_one_of_yamls_core_tags
    ["!ruby/string A", "!secret A", "! A", "!!binary QQ=="].each do |value|
      read("title: #{value}\n")

      assert_equal "it has a tag at line 1, column 8 that is not one of YAML's core tags", problem, value
    end
  end

  def test_reads_yamls_core_tags
    read("title: !!str 1\nrelease-without-tag: !!bool true\n")

    assert_nil problem
  end

  def test_refuses_a_key_given_twice
    read("title: A\n\"title\": B\n")

    assert_equal "it gives the key at line 2, column 1 twice", problem
  end

  def test_reads_two_keys_that_are_no_scalars
    read("? [a]\n: 1\n? [b]\n: 2\n")

    assert_nil problem
  end

  def test_refuses_nesting_deeper_than_any_setting_without_running_out_of_stack
    read("#{'[' * 10_000}#{']' * 10_000}\n")

    assert_equal "it nests mappings and lists more than 16 deep at line 1, column 17", problem
  end

  def test_reads_nesting_as_deep_as_its_limit
    read("#{'[' * 15}#{']' * 15}\n")

    assert_nil problem
  end

  private

  def read(text) = @text = text

  def problem = Cutter::YamlTree.new(Psych.parse_stream(@text)).problem
end
