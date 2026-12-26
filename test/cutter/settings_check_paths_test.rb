# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckPathsTest < Minitest::Test
  DOCS = { "paths" => "docs/**/*.md", "before" => 'tag: "v', "after" => '"' }.freeze

  def initialize(name)
    super
    # A file whose only setting is the entry.
    @document = {}
  end

  def test_takes_paths_with_the_text_around_the_version
    assert_nil problem(DOCS)
  end

  def test_refuses_an_entry_with_neither_a_path_nor_paths
    assert_equal "version-files[0] has no path and no paths", problem(DOCS.except("paths"))
  end

  def test_refuses_a_path_beside_paths
    assert_equal "version-files[0] has both a path and paths: give one or the other",
                 problem(DOCS.merge("path" => "README.md"))
  end

  def test_refuses_a_kind_beside_paths
    assert_equal "version-files[0] has paths and a kind: give a kind with a path, and before and after with paths",
                 problem({ "paths" => "**/package.json", "kind" => "package.json" })
  end

  private

  def problem(entry) = Cutter::SettingsCheck.problem(@document.merge("version-files" => [entry]))&.to_s
end
