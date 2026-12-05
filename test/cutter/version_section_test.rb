# frozen_string_literal: true

require "test_helper"
require "cutter/version_line"

class VersionSectionTest < Minitest::Test
  CARGO = Cutter::VersionLine.new(below: "[package]", before: 'version = "', after: '"')
  MARKED = Cutter::VersionLine.new(below: "§ Install", before: "v", after: "")
  MANIFEST = <<~TOML
    [workspace]
    version = "9.9.9"

    [package]
    name = "invoice"
    version = "0.3.2" # the current version

    [dependencies]
    serde = { version = "1.0.0" }
  TOML

  def test_looks_only_below_the_first_line_that_starts_with_the_text_below
    assert_equal "0.3.2", CARGO.stated(MANIFEST)
  end

  def test_states_nothing_without_a_line_below_the_text_below
    assert_nil CARGO.stated(%([package]\nname = "invoice"\n))
  end

  def test_states_nothing_without_the_line_the_text_below_starts
    assert_nil CARGO.stated(%(version = "0.3.2"\n))
  end

  def test_looks_no_further_than_the_next_line_that_starts_as_the_text_below_does
    workspace = <<~TOML
      [package]
      name = "invoice"
      version.workspace = true

      [dependencies]
      version = "1.0.0"
    TOML

    assert_nil CARGO.stated(workspace)
  end

  def test_takes_a_section_that_runs_to_the_end_of_the_file
    readme = Cutter::VersionLine.new(below: "## Install", before: "tag: \"v", after: '"')

    assert_equal "0.4.0", readme.stated(%(# Invoice\n\n## Install\n\n```ruby\ngem "invoice", tag: "v0.4.0"\n```\n))
  end

  def test_compares_the_first_character_of_the_text_below_whole
    assert_equal "0.4.0", MARKED.stated("§ Install\n v0.4.0\n")
  end

  def test_ends_a_section_at_a_line_that_starts_with_the_first_character_of_the_text_below
    assert_nil MARKED.stated("§ Install\n§ v0.4.0\n")
  end
end
