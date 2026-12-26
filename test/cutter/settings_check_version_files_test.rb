# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckVersionFilesTest < Minitest::Test
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  CARGO = { "path" => "Cargo.toml", "below" => "[package]", "before" => 'version = "', "after" => '"' }.freeze

  def initialize(name)
    super
    # A file whose only setting is the files of one project.
    @document = {}
  end

  def test_reads_files_by_a_kind_or_by_their_own_line
    assert_nil problem(GEM, CARGO)
  end

  def test_names_a_kind_cutter_does_not_know
    assert_equal "version-files[0].kind is not a kind Cutter knows: version.rb, gemspec, package.json, Cargo.toml, " \
                 "pyproject.toml, Gemfile.lock, Cargo.lock, uv.lock, or package-lock.json",
                 problem(GEM.merge("kind" => "setup.py"))
  end

  def test_refuses_a_kind_beside_a_line_of_its_own
    assert_equal "version-files[0] has a kind and its own before and below: give one or the other",
                 problem(GEM.merge("before" => "v", "below" => "#"))
  end

  def test_names_the_text_a_line_of_its_own_lacks
    assert_equal ["version-files[0] has no kind, and no after",
                  "version-files[0] has no kind, and no before and after"],
                 [problem({ "path" => "VERSION", "before" => "" }), problem({ "path" => "VERSION" })]
  end

  def test_refuses_a_line_break_in_a_lines_text
    assert_equal "version-files[0].after holds a line break", problem(CARGO.merge("after" => "\"\n"))
  end

  def test_refuses_an_empty_text_to_look_below
    assert_equal "version-files[0].below is empty", problem(CARGO.merge("below" => ""))
  end

  def test_names_a_key_that_is_no_key_of_a_version_file
    assert_equal "version-files[0].pattern is not a key of a version file", problem(GEM.merge("pattern" => "v"))
  end

  def test_refuses_an_entry_beside_packages_that_names_none
    shared = GEM.merge("path" => "gems/{package}/version.rb")
    document = { "version-files" => [shared, GEM], "packages" => [{ "prefix" => "a/", "changelog" => "a.md" }] }

    assert_equal "version-files[1] is beside packages, and has no {package} in its path, paths, before, after, or " \
                 "below: without it, two packages would write one place, so give it, or put the entry in one " \
                 "package's version-files", Cutter::SettingsCheck.problem(document).to_s
  end

  def test_reads_each_packages_files_in_its_entry
    packages = [{ "prefix" => "a/", "changelog" => "a.md", "version-files" => [GEM.merge("kind" => "x")] }]

    assert_equal "packages[0].version-files[0].kind is not a kind Cutter knows: version.rb, gemspec, package.json, " \
                 "Cargo.toml, pyproject.toml, Gemfile.lock, Cargo.lock, uv.lock, or package-lock.json",
                 Cutter::SettingsCheck.problem("packages" => packages).to_s
  end

  private

  def problem(*files) = Cutter::SettingsCheck.problem(@document.merge("version-files" => files))&.to_s
end
