# frozen_string_literal: true

require "test_helper"
require "cutter/build"

class BuildTest < Minitest::Test
  def test_puts_the_build_number_after_a_hyphen_and_the_version
    assert_equal %w[4.1.0-1 4.1.0-12], [build("4.1.0", 1), build("4.1.0", 12)].map(&:to_s)
  end

  def test_writes_a_build_number_after_a_prerelease_part_with_ten_digits
    assert_equal %w[4.1.0-dev-0000000001 4.1.0-rc.1-0000000012],
                 [build("4.1.0-dev", 1), build("4.1.0-rc.1", 12)].map(&:to_s)
  end

  def test_orders_builds_of_one_version_by_their_numbers
    assert_operator build("4.1.0", 9), :<, build("4.1.0", 10)
    assert_operator build("4.1.0-dev", 9), :<, build("4.1.0-dev", 10)
  end

  def test_states_the_version_it_is_a_build_of
    assert_equal "4.1.0-dev", build("4.1.0-dev", 3).stated.to_s
  end

  def test_makes_the_next_build_of_its_version
    assert_equal "4.1.0-dev-0000000004", build("4.1.0-dev", 3).next_build.to_s
  end

  def test_is_no_stable_version_and_has_no_release_branch
    assert_equal [false, nil], [build("4.1.1", 1).stable?, build("4.1.1", 1).release_branch]
  end

  private

  def build(declared, number) = Cutter::Build.new(Cutter::Version.parse(declared), number)
end
