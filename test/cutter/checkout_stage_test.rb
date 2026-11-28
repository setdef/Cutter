# frozen_string_literal: true

require "fileutils"
require "test_helper"
require "support/checkout_test_case"

# What Checkout#stage lists, which the record step reads for a change under
# .github/workflows/ before it pushes.
class CheckoutStageTest < CheckoutTestCase
  def setup
    super
    trunk.push(".github/workflows/ci.yml" => "name: CI\n")
    checkout.fetch
  end

  def test_lists_a_file_it_deleted
    File.delete(path(".github/workflows/ci.yml"))

    assert_equal %w[.github/workflows/ci.yml], checkout.stage
  end

  def test_lists_both_places_of_a_file_it_moved
    FileUtils.mv(path(".github/workflows/ci.yml"), path("ci.yml"))

    assert_equal %w[.github/workflows/ci.yml ci.yml], checkout.stage.sort
  end

  def test_lists_a_file_whose_name_git_would_put_in_quotes_as_it_is_named
    File.write(path(".github/workflows/é.yml"), "name: CI\n")

    assert_equal %w[.github/workflows/é.yml], checkout.stage
  end

  def test_lists_a_file_it_changed_through_a_symbolic_link
    File.symlink(path(".github/workflows"), path("workflows"))
    commit_staged
    File.write(path("workflows/ci.yml"), "name: Changed\n")

    assert_equal %w[.github/workflows/ci.yml], checkout.stage
  end

  private

  def commit_staged
    checkout.stage
    checkout.commit("chore: link")
  end
end
