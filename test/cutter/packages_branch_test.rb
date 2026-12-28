# frozen_string_literal: true

require "test_helper"
require "cutter/package_line"
require "cutter/packages"
require "cutter/sole_project"

class PackagesBranchTest < Minitest::Test
  def initialize(name)
    super
    lines = %w[a/ a/b/].map { Cutter::PackageLine.new(it, "#{it}CHANGELOG.md") }
    @packages = Cutter::Packages.new(lines, "CHANGELOG.md")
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
    assert_empty Cutter::SoleProject.new("CHANGELOG.md").of_branch("release/1.0")
  end

  private

  def changelogs_of_branch(name) = @packages.of_branch(name).map(&:changelog)
end
