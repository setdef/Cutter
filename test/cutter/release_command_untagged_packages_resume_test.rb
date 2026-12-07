# frozen_string_literal: true

require "test_helper"
require "support/untagged_packages_test_case"

class ReleaseCommandUntaggedPackagesResumeTest < UntaggedPackagesTestCase
  def test_goes_on_to_record_a_package_that_an_earlier_try_published
    held = BillingRepository::HELD
    @github = FakeGitHub.new(**held, releases: [*held.fetch(:releases), "invoice/v0.4.0"], jobs: PASSED)
    run_packages

    assert_equal [["receipt/v1.3.0"], "record-tag=#{TAGS.join(' ')}\n"],
                 [github.published.map(&:tag), outputs.lines.fetch(-2)]
  end

  def test_says_that_it_goes_on_to_record_the_package_an_earlier_try_published
    held = BillingRepository::HELD
    @github = FakeGitHub.new(**held, releases: [*held.fetch(:releases), "invoice/v0.4.0"], jobs: PASSED)
    run_packages

    assert_includes summary, "GitHub has published invoice/v0.4.0 of #{SHA}, and "
  end
end
