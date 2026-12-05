# frozen_string_literal: true

require "test_helper"
require "cutter/version"

class VersionTest < Minitest::Test
  def test_reads_and_writes_three_numbers
    assert_equal "10.20.300", Cutter::Version.parse("10.20.300").to_s
  end

  def test_reads_three_numbers_that_a_file_states
    assert_equal "0.10.3", Cutter::Version.read("0.10.3").to_s
  end

  def test_reads_no_version_from_text_that_is_not_three_numbers
    unreadable = ["1.0", "1.0.0.1", "1.0.0-rc.1", "1.0.0+build.5", "1.0.0.pre", "v1.0.0", "", "1.0.0\n"]

    assert_equal(Array.new(unreadable.size), unreadable.map { Cutter::Version.read(it) })
  end

  def test_orders_by_each_number_in_turn_and_not_as_text
    versions = %w[0.10.0 1.0.0 0.9.1 0.9.0].map { Cutter::Version.parse(it) }

    assert_equal %w[0.9.0 0.9.1 0.10.0 1.0.0], versions.sort.map(&:to_s)
  end

  def test_names_the_release_branch_of_a_patch_from_1_0_0_on
    assert_equal(["release/1.0", "release/12.30"], %w[1.0.1 12.30.4].map { Cutter::Version.parse(it).release_branch })
  end

  def test_names_no_release_branch_for_any_other_version
    assert_equal([nil, nil, nil], %w[1.1.0 2.0.0 0.4.1].map { Cutter::Version.parse(it).release_branch })
  end

  def test_is_stable_from_1_0_0_on
    refute_predicate Cutter::Version.parse("0.9.9"), :stable?
    assert_predicate Cutter::Version.parse("1.0.0"), :stable?
  end
end
