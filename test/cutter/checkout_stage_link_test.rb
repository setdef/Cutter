# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "support/checkout_test_case"

class CheckoutStageLinkTest < CheckoutTestCase
  def setup
    super
    # The record step reads the staged list for a change under .github/workflows/
    # before it pushes.
    trunk.push(".github/workflows/ci.yml" => "name: CI\n")
    checkout.fetch
  end

  def test_lists_a_file_it_changed_through_a_symbolic_link
    File.symlink(path(".github/workflows"), path("workflows"))
    commit_staged
    File.write(path("workflows/ci.yml"), "name: Changed\n")

    assert_equal %w[.github/workflows/ci.yml], checkout.stage
  end

  def test_lists_the_folder_itself_when_a_symbolic_link_takes_its_place
    workflows = path(".github/workflows")
    FileUtils.rm_rf(workflows)
    File.symlink(path("docs"), workflows)

    assert_includes checkout.stage, ".github/workflows"
  end

  private

  def commit_staged
    checkout.stage
    checkout.commit("chore: link")
  end
end
