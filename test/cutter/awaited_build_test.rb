# frozen_string_literal: true

require "test_helper"
require "support/awaited_stable"
require "support/untagged_packages_test_case"
require "support/version_commit_test_case"
require "support/version_test_case"

class AwaitedStableVersionCommitTest < VersionCommitTestCase
  def test_writes_nothing_past_a_1_0_0_tag_that_is_not_published
    stated = version("1.0.0")
    declare(stated, trunk: AwaitedStable::TRUNK, tags: AwaitedStable::TAGS)
    tip({ GEM => stated })
    run_untagged

    assert_equal [[], []], [written, github.published]
  end
end

class AwaitedStableVersionCommandTest < VersionTestCase
  def test_names_no_version_past_a_1_0_0_tag_that_is_not_published
    @github = FakeGitHub.new(**InvoiceRepository::HELD, trunk: AwaitedStable::TRUNK, tags: AwaitedStable::TAGS)
    run_with(TRUNK)

    assert_equal "commit=\nversion=\ntag=\nversions={}\n", outputs
  end
end

class AwaitedStablePackagesTest < UntaggedPackagesTestCase
  def setup
    tags = BillingRepository::HELD.fetch(:tags).except("invoice/v0.4.0")
    held(**BillingRepository::HELD, tags: tags.merge("invoice/v1.0.0" => "5c3d4e0#{'0' * 33}"))
    run_packages
  end

  def test_holds_back_only_the_package_of_the_tag
    said = annotations.scan("::notice::invoice/v1.0.0 has no published release").size

    assert_equal [["receipt/v1.3.0"], 1], [github.published.map(&:tag), said]
  end
end
