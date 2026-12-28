# frozen_string_literal: true

require "test_helper"
require "cutter/packages"

class PackagesBranchTest < Minitest::Test
  NESTED = "a/ a/CHANGELOG.md\na/b/ a/b/CHANGELOG.md\n"

  def initialize(name)
    super
    @packages = Cutter::Packages.read(NESTED, "CHANGELOG.md")
  end

  def test_gives_a_release_branch_to_the_package_whose_prefix_it_starts_with
    assert_equal([%w[a/b/CHANGELOG.md], %w[a/CHANGELOG.md]],
                 %w[a/b/release/1.0 a/release/1.0].map { changelogs_of_branch(it) })
  end

  def test_gives_a_projects_release_branch_to_no_package
    assert_empty changelogs_of_branch("release/1.0")
  end

  def test_gives_a_branch_to_no_package_when_it_is_no_packages_release_branch
    names = %w[b/release/1.0 a/b/c/release/1.0 a/release/1.0.1 a/b/ trunk]

    assert_equal([[]] * 5, names.map { changelogs_of_branch(it) })
  end

  def test_gives_a_branch_to_no_package_of_a_project
    assert_empty Cutter::Packages.read("", "CHANGELOG.md").of_branch("release/1.0")
  end

  def test_lists_each_packages_release_branch_in_the_inputs_order
    assert_equal %w[a/release/X.Y a/b/release/X.Y], @packages.release_branches
  end

  def test_lists_no_release_branch_for_a_project
    assert_empty Cutter::Packages.read("", "CHANGELOG.md").release_branches
  end

  private

  def changelogs_of_branch(name) = @packages.of_branch(name).map(&:changelog)
end
