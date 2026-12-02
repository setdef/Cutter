# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"
require "cutter/stray_tag"

class TagStableTest < Minitest::Test
  def test_moves_stable_for_a_version_from_one_on
    assert_equal([true, true, true], %w[v1.0.0 v1.0.1 v2.3.0].map { Cutter::Tag.new(it).moves_stable? })
  end

  def test_moves_no_stable_for_a_0_x_y_version
    refute_predicate Cutter::Tag.new("v0.9.9"), :moves_stable?
  end

  def test_moves_no_stable_for_a_name_that_is_no_version
    refute_predicate Cutter::Tag.new("v1.0"), :moves_stable?
  end

  def test_moves_no_stable_for_a_packages_tag
    refute_predicate Cutter::PackageTag.new("invoice/v1.1.0", "invoice/"), :moves_stable?
  end

  def test_moves_no_stable_for_a_tag_of_no_package
    refute_predicate Cutter::StrayTag.new("v1.1.0", ["invoice/"]), :moves_stable?
  end
end
