# frozen_string_literal: true

require "test_helper"
require "cutter/settings_yaml"

class SettingsYamlTest < Minitest::Test
  def initialize(name)
    super
    @yaml = nil
  end

  def test_loads_a_mapping
    loaded = problem("title: Invoice\nrelease-without-tag: false\n")

    assert_equal [nil, { "title" => "Invoice", "release-without-tag" => false }], [loaded, document]
  end

  def test_has_no_document_before_it_reads_the_text
    @yaml = Cutter::SettingsYaml.new("title: Invoice\n")

    assert_nil document
  end

  def test_refuses_a_file_over_512_kib_before_it_parses_it
    assert_equal ["it is over 512 KiB, the most Cutter reads", nil],
                 [problem("title: A\n#{'#' * 524_279}\n"), problem("title: A\n#{'#' * 524_278}\n")]
  end

  def test_says_where_libyaml_stopped_and_never_quotes_the_file
    assert_equal "it is not YAML: did not find expected ',' or ']' while parsing a flow sequence at line 1 column 8",
                 problem("title: [secret\n")
  end

  def test_gives_the_line_and_column_of_libyaml
    problem("title: x\n b: 2\n")

    assert_equal [2, 3], [@yaml.line, @yaml.column]
  end

  def test_gives_no_line_or_column_for_a_text_that_is_yaml
    problem("title: x\n")

    assert_equal [nil, nil], [@yaml.line, @yaml.column]
  end

  def test_gives_no_line_or_column_for_a_text_that_psych_refuses_for_another_reason
    problem("a: &x 1\nb: *x\n")

    assert_equal [nil, nil], [@yaml.line, @yaml.column]
  end

  def test_reads_a_text_with_no_document_as_nothing
    empty = [problem(""), document]
    comments = [problem("# title: Invoice\n"), document]

    assert_equal [[nil, nil]] * 2, [empty, comments]
  end

  private

  def problem(text) = (@yaml = Cutter::SettingsYaml.new(text)).problem

  def document = @yaml&.document
end
