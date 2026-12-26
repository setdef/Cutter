# frozen_string_literal: true

require "test_helper"
require "support/child_ruby"
require "support/scratch_repository"

class CutterExecutableTest < Minitest::Test
  EXE = File.expand_path("../../exe/cutter", __dir__)

  def test_shows_its_help_with_the_standard_library_alone
    out, err, status = ChildRuby.capture({}, EXE, "--help", stdin_data: "")

    assert_equal ["", 0], [err, status.exitstatus]
    assert_includes out, "Usage:\n"
  end

  def test_lints_a_project_with_the_standard_library_alone
    files = { ".config/cutter.yml" => "title: 3\n", "CHANGELOG.md" => "## [Unreleased]\n" }
    out, err, status = ScratchRepository.open(files) { ChildRuby.capture({}, EXE, "lint", "-C", it, stdin_data: "") }

    assert_equal [".config/cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n", "", 1],
                 [out, err, status.exitstatus]
  end

  def test_writes_a_projects_settings_with_the_standard_library_alone
    out, err, status, written = ScratchRepository.open({ "CHANGELOG.md" => "# Changelog\n" }) do |root|
      [*ChildRuby.capture({}, EXE, "init", "-C", root, "--no-input", stdin_data: ""),
       File.binread(File.join(root, ".config/cutter.yml"))]
    end

    assert_equal ["Wrote .config/cutter.yml.\n", "", 0, "{}\n"],
                 [out.lines.first, err, status.exitstatus, written.lines.last]
  end

  def test_reads_utf8_words_and_files_where_the_locale_is_ascii
    files = { "é/é.yml" => "changelog: é/CHANGELOG.md\n",
              "é/CHANGELOG.md" => "## [Unreleased]\n\n### Added\n\n- A café.\n" }
    out, err, status = ScratchRepository.open(files) do |root|
      ChildRuby.capture({ "LC_ALL" => "C" }, EXE, "lint", "-C", File.join(root, "é"), "é.yml", stdin_data: "")
    end

    assert_equal ["No problems in é.yml, é/CHANGELOG.md.\n", "", 0], [out, err, status.exitstatus]
  end

  def test_suggests_a_command_with_the_standard_library_alone
    _, err, status = ChildRuby.capture({}, EXE, "hlep", stdin_data: "")

    assert_equal ["cutter: unknown command hlep; did you mean help?\n", 2], [err, status.exitstatus]
  end
end
