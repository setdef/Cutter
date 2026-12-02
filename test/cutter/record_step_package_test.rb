# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/record_step_test_case"

class RecordStepPackageTest < RecordStepTestCase
  VARIABLES = RecordStepTestCase::VARIABLES.merge("GITHUB_REF_NAME" => "invoice/v0.4.0",
                                                  "CUTTER_PACKAGES" => BillingRepository::PACKAGES).freeze
  RECEIPT = "## [Unreleased]\n\n### Added\n\n- `receipt print` prints it.\n"

  def initialize(name)
    super
    @github = FakeGitHub.new(**BillingRepository::HELD)
    @checkout = FakeCheckout.new({ BillingRepository::INVOICE => InvoiceChangelog::TAGGED,
                                   BillingRepository::RECEIPT => RECEIPT })
  end

  def test_records_the_packages_tag_in_its_changelog_alone
    record

    assert_equal ["chore: record invoice/v0.4.0 in the changelog", RECEIPT],
                 [pushed.last.message, pushed_file(BillingRepository::RECEIPT)]
    assert pushed_file(BillingRepository::INVOICE).start_with?("## [Unreleased]\n\n## [0.4.0] - 2026-11-27\n")
  end

  def test_links_the_packages_release_at_the_foot_of_its_changelog
    record

    assert pushed_file(BillingRepository::INVOICE).end_with?(
      "[Unreleased]: https://github.com/acme/invoice/compare/invoice/v0.4.0...HEAD\n" \
      "[0.4.0]: https://github.com/acme/invoice/releases/tag/invoice/v0.4.0\n"
    )
  end

  def test_runs_the_record_command_with_the_packages_versions_prefix_and_changelog
    record

    assert_equal [{ "CUTTER_VERSION" => "0.4.0", "CUTTER_PREVIOUS_VERSION" => "0.3.2",
                    "CUTTER_TAG_PREFIX" => "invoice/", "CUTTER_CHANGELOG" => BillingRepository::INVOICE }], command.runs
  end
end
