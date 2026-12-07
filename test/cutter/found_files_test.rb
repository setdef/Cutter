# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundFilesTest < FoundFilesTestCase
  # GitHub's answer for a tree it cut short.
  CutShort = Struct.new(:requests) do
    def tree(_commit) = nil
  end

  def test_finds_each_file_of_a_kind_that_states_the_release_before_wherever_it_is
    hold("lib/invoice/version.rb" => ruby("0.3.2"), "bindings/node/package.json" => json("0.3.2"))

    assert_equal ["lib/invoice/version.rb", "bindings/node/package.json"], found
  end

  def test_leaves_alone_a_file_that_states_another_version_or_none
    hold("lib/invoice/version.rb" => ruby("0.3.2"), "test/fixtures/package.json" => json("1.0.0"),
         "package.json" => %({"name": "invoice", "private": true}\n), "README.md" => "0.3.2\n")

    assert_equal ["lib/invoice/version.rb"], found
  end

  def test_finds_nothing_and_asks_nothing_before_the_first_release
    hold("lib/invoice/version.rb" => ruby("0.3.2"))

    assert_equal [[], []], [found(before: Before.new(COMMIT, nil)), github.requests]
  end

  def test_finds_nothing_in_a_tree_github_cut_short
    @github = CutShort.new([])

    assert_empty found
  end

  def test_finds_nothing_among_more_manifests_than_it_reads
    hold((0..Cutter::FoundManifests::MOST).to_h { ["examples/#{it}/package.json", json("0.3.2")] })

    assert_equal [[], %i[tree tree]], [found, github.requests]
  end
end
