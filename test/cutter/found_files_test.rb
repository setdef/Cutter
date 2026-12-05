# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundFilesTest < FoundFilesTestCase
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

    assert_equal [[], []], [found(before: Before.new(nil)), github.requests]
  end

  def test_finds_nothing_in_a_tree_github_cut_short
    cut_short("lib/invoice/version.rb" => ruby("0.3.2"))

    assert_empty found
  end

  def test_finds_nothing_among_more_files_of_its_kinds_than_it_reads
    hold((0..Cutter::Discovery::MOST).to_h { ["examples/#{it}/package.json", json("0.3.2")] })

    assert_equal [[], [:tree]], [found, github.requests]
  end

  def test_finds_a_packages_files_under_its_changelogs_folder_alone
    released = ruby("0.3.2")
    hold("gems/invoice/lib/invoice/version.rb" => released, "gems/receipt/lib/receipt/version.rb" => released)
    package = Cutter::Package.new("invoice/", "gems/invoice/CHANGELOG.md")

    assert_equal ["gems/invoice/lib/invoice/version.rb"], found(package)
  end

  def test_reads_each_file_once_and_finds_once_for_a_commit
    hold("package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK)
    project = Cutter::Project.new("CHANGELOG.md")
    2.times { project.version_files.at(github, COMMIT, RELEASED).versions }

    assert_equal %i[tree file file], github.requests
  end
end
