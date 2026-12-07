# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundLockfilesTest < FoundFilesTestCase
  def test_finds_a_crates_lines_in_its_workspaces_lockfile_outside_its_packages_folder
    hold("crates/invoice/Cargo.toml" => toml("package", "0.3.2"), "crates/invoice/CHANGELOG.md" => "",
         "Cargo.lock" => CARGO_LOCK)

    assert_equal ["crates/invoice/Cargo.toml", "Cargo.lock"],
                 found(Cutter::Package.new("invoice/", "crates/invoice/CHANGELOG.md"))
  end

  def test_finds_no_lockfile_for_a_manifest_it_leaves_alone
    hold("Cargo.toml" => %([package]\nname = "invoice"\nversion.workspace = true\n), "Cargo.lock" => CARGO_LOCK)

    assert_empty found
  end

  def test_finds_no_lockfile_for_a_manifest_that_names_no_package
    hold("Cargo.toml" => %([package]\nversion = "0.3.2"\n), "Cargo.lock" => CARGO_LOCK)

    assert_equal ["Cargo.toml"], found
  end

  def test_finds_a_python_projects_lines_by_its_name_as_uv_writes_it
    hold("pyproject.toml" => toml("project", "0.3.2", "Invoice_Tools"), "uv.lock" => UV_LOCK)

    assert_equal ["pyproject.toml", "uv.lock"], found
  end

  def test_finds_a_packages_lines_in_the_lockfile_beside_it
    hold("package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK)

    assert_equal ["package.json", "package-lock.json", "package-lock.json"], found
  end

  def test_finds_no_lockfile_where_none_is
    hold("package.json" => json("0.3.2"), "pyproject.toml" => toml("project", "0.3.2"))

    assert_equal ["package.json", "pyproject.toml"], found
  end
end
