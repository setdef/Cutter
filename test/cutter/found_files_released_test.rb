# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundFilesReleasedTest < FoundFilesTestCase
  GEM = "lib/invoice/version.rb"

  def test_finds_a_file_that_stated_the_release_before_in_its_tagged_tree_and_reads_it_at_the_commit
    hold({ GEM => ruby("1.0.0") }, { GEM => ruby("0.3.2") })

    assert_equal [[GEM], ["1.0.0"]], [found, stated]
  end

  def test_finds_a_lockfile_raised_with_its_manifest
    raised = CARGO_LOCK.sub(%(invoice"\nversion = "0.3.2), %(invoice"\nversion = "1.0.0))
    hold({ "Cargo.toml" => toml("package", "1.0.0"), "Cargo.lock" => raised },
         { "Cargo.toml" => toml("package", "0.3.2"), "Cargo.lock" => CARGO_LOCK })

    assert_equal [%w[Cargo.toml Cargo.lock], %w[1.0.0 1.0.0]], [found, stated]
  end

  def test_finds_a_file_that_states_the_release_before_at_the_commit_alone
    hold({ GEM => ruby("0.3.2") }, { GEM => ruby("0.3.1") })

    assert_equal [GEM], found
  end

  def test_finds_a_file_after_a_first_release_whose_version_no_commit_has_yet
    hold({ GEM => ruby("0.0.0") }, { GEM => ruby("0.3.2") })

    assert_equal [GEM], found(before: Before.new(COMMIT, RELEASED.previous, nil))
  end

  def test_finds_each_line_once_when_both_trees_state_the_release_before
    released = { "package.json" => json("0.3.2"), "package-lock.json" => PACKAGE_LOCK }
    hold(released, released)

    assert_equal ["package.json", "package-lock.json", "package-lock.json"], found
  end

  def test_leaves_out_a_file_that_is_gone_from_the_commit_or_states_no_version_there
    hold({ "package.json" => %({"name": "invoice", "private": true}\n) },
         { GEM => ruby("0.3.2"), "package.json" => json("0.3.2") })

    assert_empty found
  end
end
