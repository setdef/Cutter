# frozen_string_literal: true

require "support/artifact_folder"
require "support/billing_repository"
require "support/toggled"
require "support/untagged_test_case"

class UntaggedPackagesTestCase < UntaggedTestCase
  include Toggled.on(:untagged_packages)

  # A run for trunk at 4f2a9c1 in a repository of two gems, each of whose
  # changelogs calls for a version, and whose build put each gem's file in
  # a folder named by its tag prefix.
  TAGS = %w[invoice/v0.4.0 receipt/v1.3.0].freeze
  FILES = { "invoice/invoice-0.4.0.gem" => "invoice", "receipt/receipt-1.3.0.gem" => "receipt" }.freeze

  def initialize(name)
    super
    hold(BillingRepository::HELD.fetch(:files))
  end

  private

  def hold(files)
    # The repository holds `files`, and no tag of the version trunk's
    # commit would release.
    tags = BillingRepository::HELD.fetch(:tags).except("invoice/v0.4.0")
    @github = FakeGitHub.new(**BillingRepository::HELD, tags:, files:, jobs: PASSED)
  end

  def run_packages(files = FILES)
    ArtifactFolder.open(files) do |folder|
      run_untagged({ "CUTTER_PACKAGES" => BillingRepository::PACKAGES, "CUTTER_ARTIFACT_PATH" => folder },
                   record: { packages: BillingRepository::PACKAGES, tags: TAGS })
    end
  end
end
