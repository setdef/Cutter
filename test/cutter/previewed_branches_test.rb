# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "cutter/previewed_branches"

class PreviewedBranchesTest < Minitest::Test
  PACKAGES = %w[invoice/ gems/receipt/].freeze

  def self.of(prefixes = [])
    packages = prefixes.map { { "prefix" => it, "changelog" => "#{it}CHANGELOG.md" } }
    Cutter::PreviewedBranches.new(Cutter::FileSettings.new({ "packages" => packages }))
  end

  def test_has_trunk_and_each_branch_of_fixes_to_one_minor_version
    names = %w[trunk release/1.0 release/0.4 release/12.30]

    assert_equal names, among(names)
  end

  def test_lacks_a_branch_whose_name_goes_past_the_two_numbers
    assert_empty among(["release/1.0.1", "release/1.0-fix", "release/1.0/next", "release/1.0\nrelease/1.1",
                        "xrelease/1.0", "release/1", "release/1.", "release/.1", "release/1.x", "feature/csv"])
  end

  def test_lacks_a_branch_whose_numbers_have_a_leading_zero
    assert_empty among(%w[release/01.0 release/1.00])
  end

  def test_has_the_release_branches_of_each_package_and_the_projects
    names = %w[release/1.0 invoice/release/1.0 gems/receipt/release/2.3]

    assert_equal names, among(names, PACKAGES)
  end

  def test_lacks_a_packages_branch_with_no_packages
    assert_empty among(%w[invoice/release/1.0])
  end

  def test_lacks_a_package_branch_of_another_prefix
    assert_empty among(%w[ledger/release/1.0 gems/release/1.0 gems/invoice/release/1.0], PACKAGES)
  end

  def test_gives_a_package_branch_to_the_prefix_it_ends_with
    names = %w[a/release/1.0 a/b/release/1.0]

    assert_equal([names, names.take(1)], [%w[a/ a/b/], %w[a/]].map { among(names, it) })
  end

  def test_lacks_a_package_branch_whose_name_goes_past_the_two_numbers
    assert_empty among(["invoice/release/1.0.1", "invoice/release/1.0-fix", "invoice/release/1.0/next",
                        "invoice/release/1.0\ninvoice/release/1.1", "xinvoice/release/1.0", "invoice/release/1",
                        "invoice/release/01.0", "invoice/release/", "invoice/", "invoice"], PACKAGES)
  end

  private

  def among(names, prefixes = []) = names.select { self.class.of(prefixes).include?(it) }
end
