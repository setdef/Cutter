# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "cutter/version"
require "support/fake_github"
require "support/lockfiles"

class FoundFilesTest < Minitest::Test
  include Lockfiles

  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  Before = Data.define(:previous_version)
  RELEASED = Before.new(Cutter::Version.parse("0.3.2"))

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  def test_finds_a_file_of_a_kind_that_states_the_release_before_wherever_it_is
    hold("lib/invoice/version.rb" => ruby("0.3.2"), "bindings/node/package.json" => json("0.3.2"))

    assert_equal ["lib/invoice/version.rb", "bindings/node/package.json"], found
  end

  def test_leaves_alone_a_file_that_states_another_version
    hold("lib/invoice/version.rb" => ruby("0.3.2"), "test/fixtures/package.json" => json("1.0.0"),
         "package.json" => %({"name": "invoice", "private": true}\n))

    assert_equal ["lib/invoice/version.rb"], found
  end

  def test_finds_nothing_and_asks_nothing_before_the_first_release
    hold("lib/invoice/version.rb" => ruby("0.3.2"))

    assert_equal [[], []], [found(before: Before.new(nil)), @github.requests]
  end

  def test_finds_nothing_in_a_tree_github_cut_short
    cut_short("lib/invoice/version.rb" => ruby("0.3.2"))

    assert_empty found
  end

  def test_finds_nothing_among_more_files_of_its_kinds_than_it_reads
    hold((0..Cutter::Discovery::MOST).to_h { ["examples/#{it}/package.json", json("0.3.2")] })

    assert_equal [[], [:tree]], [found, @github.requests]
  end

  def test_finds_a_packages_files_under_its_changelogs_folder_alone
    hold("gems/invoice/lib/invoice/version.rb" => ruby("0.3.2"), "gems/receipt/lib/receipt/version.rb" => ruby("0.3.2"))
    package = Cutter::Package.new("invoice/", "gems/invoice/CHANGELOG.md")

    assert_equal ["gems/invoice/lib/invoice/version.rb"], found(package)
  end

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

  def test_reads_each_file_once_and_finds_once_for_a_commit
    hold("package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK)
    project = Cutter::Project.new("CHANGELOG.md")
    2.times { project.version_files.at(@github, COMMIT, RELEASED).versions }

    assert_equal %i[tree file file], @github.requests
  end

  private

  def hold(files) = @github = fake(files)

  def cut_short(files) = @github = fake(files, truncated: true)

  def fake(files, **state) = FakeGitHub.new(files: files.to_h { |path, text| [[path, COMMIT], text] }, **state)

  def found(project = Cutter::Project.new("CHANGELOG.md"), before: RELEASED)
    project.version_files.at(@github, COMMIT, before).files.map(&:path)
  end

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)

  def json(version) = %({\n  "name": "invoice",\n  "version": "#{version}"\n}\n)

  def toml(table, version) = %([#{table}]\nname = "invoice"\nversion = "#{version}"\n)
end
