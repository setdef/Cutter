# frozen_string_literal: true

require "test_helper"
require "support/kind_files"

class VersionSpellingTest < Minitest::Test
  GEMFILE_LOCK = "PATH\n  remote: .\n  specs:\n    invoice (1.4.5)\n\nCHECKSUMS\n  invoice (1.4.5)\n"

  def test_writes_a_pre_release_as_each_kinds_tool_writes_it
    assert_equal({ "version.rb" => "VERSION = \"2.0.0.pre.beta.1\"\n",
                   "pyproject.toml" => "[project]\nversion = \"2.0.0b1\"\n",
                   "Cargo.toml" => "[package]\nversion = \"2.0.0-beta.1\"\n",
                   "package.json" => "\"version\": \"2.0.0-beta.1\"\n" }, KindFiles.written(KindFiles::BETA))
  end

  def test_writes_a_version_of_three_numbers_alike_in_every_kind
    assert_equal ["1.5.0"], KindFiles.written(Cutter::Version.parse("1.5.0")).values.map { it[/\d[^"]*/] }.uniq
  end

  def test_writes_both_lines_of_a_gemfile_lock_in_rubygems_form
    text = KindFiles.of("Gemfile.lock").reduce(GEMFILE_LOCK) { |result, file| file.written(result, KindFiles::BETA) }

    assert_equal 2, text.scan("invoice (2.0.0.pre.beta.1)").size
  end

  def test_writes_a_projects_own_declaration_as_semantic_versioning_does
    file = Cutter::VersionFile.declared({ "path" => "README.md", "before" => 'tag: "v', "after" => '"' }).first

    assert_equal "tag: \"v2.0.0-beta.1\"\n", file.written("tag: \"v1.4.5\"\n", KindFiles::BETA)
  end
end
