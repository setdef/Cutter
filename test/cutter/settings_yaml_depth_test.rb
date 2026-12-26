# frozen_string_literal: true

require "test_helper"
require "cutter/settings_yaml"

class SettingsYamlDepthTest < Minitest::Test
  TOO_DEEP = "it nests lists and mappings more than 32 deep, the most Cutter reads"
  PROBLEM = ->(text) { Cutter::SettingsYaml.new(text).problem }

  def test_reads_lists_nested_32_deep
    assert_nil PROBLEM.call("#{'[' * 32}#{']' * 32}\n")
  end

  def test_refuses_lists_and_mappings_nested_33_deep
    assert_equal [TOO_DEEP, TOO_DEEP],
                 [PROBLEM.call("#{'[' * 33}#{']' * 33}\n"), PROBLEM.call("#{'{a: ' * 33}#{'}' * 33}\n")]
  end

  def test_reads_no_further_than_the_first_level_too_deep
    # No bracket is closed, so a reader of the whole text says it isn't YAML.
    assert_equal TOO_DEEP, PROBLEM.call("[" * 65_000)
  end

  def test_counts_no_level_for_a_list_or_mapping_that_has_ended
    assert_nil PROBLEM.call("- [a]\n- {a: b}\n" * 40)
  end

  def test_reads_no_document_after_the_first
    assert_nil PROBLEM.call("title: Invoice\n---\n#{'[' * 33}\n")
  end
end
