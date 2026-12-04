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

    assert_equal [nil, { "title" => "Invoice", "release-without-tag" => false }], [loaded, @yaml.document]
  end

  def test_refuses_a_file_over_64_kib_before_it_parses_it
    assert_equal ["it is over 64 KiB, the most Cutter reads", nil],
                 [problem("title: A\n#{'#' * 65_528}\n"), problem("title: A\n#{'#' * 65_526}\n")]
  end

  def test_says_where_libyaml_stopped_and_never_quotes_the_file
    assert_equal "it is not YAML: did not find expected ',' or ']' while parsing a flow sequence at line 1 column 8",
                 problem("title: [secret\n")
  end

  def test_refuses_a_file_with_no_document_or_several
    assert_equal ["it holds no YAML document", "it holds no YAML document", "it holds more than one YAML document"],
                 [problem(""), problem("# title: Invoice\n"), problem("title: A\n---\ntitle: B\n")]
  end

  def test_refuses_a_date_or_a_symbol
    message = "it has a value YAML reads as a date, a time, or a symbol, which no setting takes; put it in quotes"

    assert_equal [message, message], [problem("title: 2026-12-03\n"), problem("title: :invoice\n")]
  end

  def test_refuses_a_core_tag_its_value_doesnt_fit_without_quoting_the_value
    assert_equal ["it has a tag at line 1, column 8, and Cutter reads none",
                  "it has a tag at line 1, column 8, and Cutter reads none"],
                 [problem("title: !!float secret\n"), problem("title: !!str {secret: 1}\n")]
  end

  private

  def problem(text) = (@yaml = Cutter::SettingsYaml.new(text)).problem
end
