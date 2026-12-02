# frozen_string_literal: true

require "test_helper"
require "cutter/packages"
require "cutter/trigger"

class TriggerTest < Minitest::Test
  PACKAGES = "invoice/ gems/invoice/CHANGELOG.md\ngems/receipt/ gems/receipt/CHANGELOG.md\n"

  def initialize(name)
    super
    @env = { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "branch" }
  end

  def test_runs_for_a_branch_of_fixes_to_one_minor_version
    assert_equal [nil, nil, nil], refusals(%w[release/1.0 release/0.4 release/12.30])
  end

  def test_refuses_a_branch_whose_name_goes_past_the_two_numbers
    names = ["release/1.0.1", "release/1.0-fix", "release/1.0/next", "release/1.0\nrelease/1.1", "xrelease/1.0",
             "release/1", "release/1.", "release/.1", "release/1.x"]

    assert_equal names, refused(names)
  end

  def test_refuses_a_branch_whose_numbers_have_a_leading_zero
    names = %w[release/01.0 release/1.00]

    assert_equal names, refused(names)
  end

  def test_runs_for_a_branch_of_fixes_to_one_minor_version_of_a_package
    assert_equal [nil, nil], refusals(%w[invoice/release/1.0 gems/receipt/release/2.3], PACKAGES)
  end

  def test_runs_for_a_projects_release_branch_when_packages_are_given
    assert_equal [nil], refusals(%w[release/1.0], PACKAGES)
  end

  def test_refuses_a_package_branch_of_a_prefix_the_input_lacks
    names = %w[ledger/release/1.0 gems/release/1.0 gems/invoice/release/1.0]

    assert_equal names, refused(names, PACKAGES)
  end

  def test_refuses_a_package_branch_when_no_packages_are_given
    assert_equal "this workflow runs for trunk, a release/X.Y branch, or a tag, not for the branch invoice/release/1.0",
                 refusals(%w[invoice/release/1.0]).first
  end

  def test_gives_a_package_branch_to_the_prefix_it_ends_with
    assert_equal [nil, nil], refusals(%w[a/release/1.0 a/b/release/1.0], "a/ a/CHANGELOG.md\na/b/ a/b/CHANGELOG.md\n")
  end

  def test_refuses_a_branch_under_a_prefix_that_is_only_the_start_of_its_package
    assert_equal %w[a/b/release/1.0], refused(%w[a/b/release/1.0], "a/ a/CHANGELOG.md\n")
  end

  def test_refuses_a_package_branch_whose_name_goes_past_the_two_numbers
    names = ["invoice/release/1.0.1", "invoice/release/1.0-fix", "invoice/release/1.0/next",
             "invoice/release/1.0\ninvoice/release/1.1", "xinvoice/release/1.0", "invoice/release/1",
             "invoice/release/01.0", "invoice/release/", "invoice/", "invoice"]

    assert_equal names, refused(names, PACKAGES)
  end

  def test_lists_each_packages_release_branch_in_what_it_runs_for
    assert_equal "this workflow runs for trunk, a release/X.Y branch, invoice/release/X.Y, " \
                 "gems/receipt/release/X.Y, or a tag, not for the branch feature/csv",
                 refusals(%w[feature/csv], PACKAGES).first
  end

  private

  def refused(branches, packages = "")
    branches.zip(refusals(branches, packages)).select { |branch, refusal| refusal&.end_with?(branch) }.map(&:first)
  end

  def refusals(branches, packages = "")
    read = Cutter::Packages.read(packages, "CHANGELOG.md")
    branches.map { |branch| Cutter::Trigger.new(@env.merge("GITHUB_REF_NAME" => branch), read).refusal }
  end
end
