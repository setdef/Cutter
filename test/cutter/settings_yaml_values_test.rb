# frozen_string_literal: true

require "test_helper"
require "cutter/settings_yaml"

class SettingsYamlValuesTest < Minitest::Test
  # The text's problem, and the document it reads as.
  READ = ->(text) { Cutter::SettingsYaml.new(text).then { [it.problem, it.document] } }

  def test_reads_plain_values_as_psych_does
    text = "release-without-tag: yes\ntitle: 0o17\nrecord-command: 1e3\na: no\nb: on\nc: 1:30\nd: 0b101\ne:\n"

    assert_equal [nil, { "release-without-tag" => true, "title" => "0o17", "record-command" => "1e3", "a" => false,
                         "b" => true, "c" => 5400, "d" => 5, "e" => nil }],
                 READ.call(text)
  end

  def test_reads_quoted_and_block_values_as_strings
    assert_equal [nil, { "a" => "true", "b" => "1", "c" => "null\n", "d" => "" }],
                 READ.call("a: 'true'\nb: \"1\"\nc: |\n  null\nd: \"\"\n")
  end

  def test_reads_lists_and_mappings_in_their_order
    assert_equal [nil, { "packages" => [{ "prefix" => "b/", "changelog" => "b.md" }, ["a", ["yes", 1]], {}] }],
                 READ.call("packages:\n  - {prefix: b/, changelog: b.md}\n  - [a, ['yes', 1]]\n  - {}\n")
  end

  def test_merges_a_merge_key_over_the_keys_before_it
    assert_equal [nil, { "title" => "B", "changelog" => "a.md" }],
                 READ.call("title: A\nchangelog: a.md\n<<: {title: B}\n")
  end

  def test_reads_the_last_of_a_key_given_twice
    assert_equal [nil, { "title" => "B" }], READ.call("title: A\n\"title\": B\n")
  end

  def test_reads_the_first_of_several_documents
    assert_equal [nil, { "title" => "A" }], READ.call("title: A\n---\ntitle: B\n")
  end

  def test_reads_a_tag_that_psych_permits
    assert_equal [nil, { "title" => "1", "changelog" => "a.md" }], READ.call("title: !!str 1\nchangelog: !!str a.md\n")
  end
end
