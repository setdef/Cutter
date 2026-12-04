# frozen_string_literal: true

require "test_helper"
require "cutter/settings_yaml"

class SettingsYamlValuesTest < Minitest::Test
  # The text's problem, and the document it reads as.
  READ = ->(text) { Cutter::SettingsYaml.new(text).then { [it.problem, it.document] } }

  def test_reads_plain_values_by_the_rules_of_the_core_schema
    text = "title: no\nrecord-command: 2026-12-03\nchangelog: :invoice\nrelease-without-tag: 0o17\n" \
           "a: 1:30\nb: 1e3\nc:\n"

    assert_equal [nil, { "title" => "no", "record-command" => "2026-12-03", "changelog" => ":invoice",
                         "release-without-tag" => 15, "a" => "1:30", "b" => 1000.0, "c" => nil }],
                 READ.call(text)
  end

  def test_reads_quoted_and_block_values_as_strings
    assert_equal [nil, { "a" => "true", "b" => "1", "c" => "null\n", "d" => ".inf\n", "e" => "" }],
                 READ.call("a: 'true'\nb: \"1\"\nc: |\n  null\nd: >\n  .inf\ne: \"\"\n")
  end

  def test_reads_lists_and_mappings_in_their_order
    assert_equal [nil, { "packages" => [{ "prefix" => "b/", "changelog" => "b.md" }, ["a", ["yes", 1]], {}],
                         "z" => [] }],
                 READ.call("packages:\n  - {prefix: b/, changelog: b.md}\n  - [a, [yes, 1]]\n  - {}\nz: []\n")
  end

  def test_reads_a_document_that_declares_an_earlier_yaml_by_the_same_rules
    assert_equal [nil, { "release-without-tag" => "yes" }], READ.call("%YAML 1.1\n---\nrelease-without-tag: yes\n")
  end

  def test_reads_a_document_of_a_plain_scalar
    assert_equal [[nil, nil], [nil, "settings"]], ["~\n", "settings\n"].map(&READ)
  end
end
