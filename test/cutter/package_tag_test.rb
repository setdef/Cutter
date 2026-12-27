# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"

class PackageTagTest < Minitest::Test
  def test_takes_the_release_branch_of_a_patch_after_its_prefix
    assert_equal "invoice/release/1.0", Cutter::PackageTag.new("invoice/v1.0.1", "invoice/").release_branch
    assert_equal "invoice/release/0.4", Cutter::PackageTag.new("invoice/v0.4.1", "invoice/").release_branch
    assert_equal "a/b/release/2.3", Cutter::PackageTag.new("a/b/v2.3.4", "a/b/").release_branch
  end

  def test_takes_no_release_branch_for_a_version_only_trunk_releases
    names = %w[invoice/v1.0.0 invoice/v1.1.0 invoice/v2.0.0 invoice/v0.4.0]

    assert_equal([nil] * 4, names.map { Cutter::PackageTag.new(it, "invoice/").release_branch })
  end

  def test_says_a_patch_is_on_neither_trunk_nor_its_release_branch
    assert_equal "on neither trunk nor invoice/release/1.0",
                 Cutter::PackageTag.new("invoice/v1.0.1", "invoice/").off_branch
  end

  def test_says_what_else_is_on_neither_trunk_nor_a_branch_it_may_come_from
    assert_equal "not on trunk, and Cutter releases a package's tag from a release branch only for a patch",
                 Cutter::PackageTag.new("invoice/v1.1.0", "invoice/").off_branch
  end
end
