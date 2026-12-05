# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundLockfilesTest < FoundFilesTestCase
  def test_finds_a_gems_lockfile_beside_its_gemspec
    hold("invoice.gemspec" => "Gem::Specification.new\n", "lib/invoice/version.rb" => ruby("0.3.2"),
         "Gemfile.lock" => GEMFILE_LOCK)

    assert_equal ["lib/invoice/version.rb", "Gemfile.lock", "Gemfile.lock"], found
  end

  def test_finds_the_lockfile_of_a_gem_whose_name_has_a_dash_in_its_folders
    hold("invoice-tools.gemspec" => "", "lib/invoice/tools/version.rb" => ruby("0.3.2"),
         "Gemfile.lock" => GEMFILE_LOCK.gsub("invoice (", "invoice-tools ("))

    assert_equal ["lib/invoice/tools/version.rb", "Gemfile.lock", "Gemfile.lock"], found
  end

  def test_takes_only_the_lines_of_a_lockfile_that_state_the_release_before
    hold("invoice.gemspec" => "", "lib/invoice/version.rb" => ruby("0.3.2"),
         "Gemfile.lock" => GEMFILE_LOCK.sub(/^CHECKSUMS.*\z/m, ""))

    assert_equal ["lib/invoice/version.rb", "Gemfile.lock"], found
  end

  def test_finds_a_crates_lockfile_in_its_workspaces_root_by_the_crates_name
    hold("crates/invoice/Cargo.toml" => toml("package", "0.3.2"), "Cargo.lock" => CARGO_LOCK,
         "Cargo.toml" => "[workspace]\nmembers = [\"crates/invoice\"]\n")

    assert_equal ["crates/invoice/Cargo.toml", "Cargo.lock"], found
  end

  def test_finds_no_lockfile_for_a_manifest_it_leaves_alone
    hold("Cargo.toml" => %([package]\nname = "invoice"\nversion.workspace = true\n), "Cargo.lock" => CARGO_LOCK)

    assert_empty found
  end

  def test_finds_a_python_projects_lockfile_by_its_name_as_uv_writes_it
    hold("pyproject.toml" => toml("project", "0.3.2").sub("invoice", "Invoice_Tools"), "uv.lock" => UV_LOCK)

    assert_equal ["pyproject.toml", "uv.lock"], found
  end

  def test_finds_a_packages_lockfile_beside_its_manifest
    hold("package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK)

    assert_equal ["package.json", "package-lock.json", "package-lock.json"], found
  end
end
