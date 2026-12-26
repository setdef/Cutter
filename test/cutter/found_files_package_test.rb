# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundFilesPackageTest < FoundFilesTestCase
  def test_finds_a_packages_files_under_its_changelogs_folder_alone
    released = ruby("0.3.2")
    hold("gems/invoice/lib/invoice/version.rb" => released, "gems/receipt/lib/receipt/version.rb" => released)
    package = Cutter::Package.new("invoice/", "gems/invoice/CHANGELOG.md")

    assert_equal ["gems/invoice/lib/invoice/version.rb"], found(package)
  end

  def test_finds_a_packages_files_in_the_whole_repository_when_its_changelog_is_at_the_root
    hold("lib/invoice/version.rb" => ruby("0.3.2"))

    assert_equal ["lib/invoice/version.rb"], found(Cutter::Package.new("invoice/", "CHANGELOG.md"))
  end

  def test_reads_each_file_once_and_finds_once_for_a_commit
    hold("package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK)
    project = Cutter::Project.new("CHANGELOG.md")
    2.times { project.files_at(github, RELEASED, Cutter::TargetVersions.new(nil)).versions }

    assert_equal %i[tree tree file file], github.requests
  end

  def test_writes_the_version_into_a_file_it_found
    released = toml("package", "0.3.2")
    hold("Cargo.toml" => released)

    assert_equal toml("package", "0.4.0"), files.fetch(0).written(released, "0.4.0")
  end
end
