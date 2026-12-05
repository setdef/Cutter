# frozen_string_literal: true

require "test_helper"
require "cutter/version_file"
require "support/lockfiles"

class VersionLockfileKindsTest < Minitest::Test
  include Lockfiles

  def initialize(name)
    super
    @files = []
  end

  def test_states_a_gems_version_on_its_path_line_and_its_checksums_line
    declare("kind" => "Gemfile.lock", "name" => "invoice")

    assert_equal [["Gemfile.lock", "0.3.2"]] * 2, stated(GEMFILE_LOCK)
  end

  def test_writes_a_gems_version_on_both_of_its_lines
    declare("kind" => "Gemfile.lock", "name" => "invoice")

    assert_equal GEMFILE_LOCK.gsub("invoice (0.3.2)", "invoice (0.4.0)"), write(GEMFILE_LOCK)
  end

  def test_states_a_crates_version_below_its_name
    declare("kind" => "Cargo.lock", "name" => "invoice")

    assert_equal [["Cargo.lock", "0.3.2"]], stated(CARGO_LOCK)
  end

  def test_states_nothing_for_a_crate_the_lockfile_lacks
    declare("kind" => "Cargo.lock", "name" => "invoice-cli")

    assert_equal [["Cargo.lock", nil]], stated(CARGO_LOCK)
  end

  def test_takes_a_python_projects_name_as_uv_writes_it
    declare("kind" => "uv.lock", "name" => "Invoice_Tools")

    assert_equal [["uv.lock", "0.3.2"]], stated(UV_LOCK)
  end

  def test_writes_a_packages_own_version_on_both_of_its_lines_and_no_dependencys
    declare("kind" => "package-lock.json")

    assert_equal PACKAGE_LOCK.gsub('"version": "0.3.2"', '"version": "0.4.0"'), write(PACKAGE_LOCK)
  end

  def test_states_a_packages_own_version_whatever_its_indentation
    declare("kind" => "package-lock.json")

    assert_equal [["package-lock.json", "0.3.2"]] * 2, stated(PACKAGE_LOCK.gsub("  ", "\t"))
  end

  private

  def declare(declaration)
    @files = Cutter::VersionFile.declared({ "path" => declaration.fetch("kind") }.merge(declaration))
  end

  def stated(text) = @files.map { [it.path, it.stated(text)] }

  def write(text) = @files.reduce(text) { |written, file| file.written(written, "0.4.0") }
end
