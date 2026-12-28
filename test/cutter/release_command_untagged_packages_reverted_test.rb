# frozen_string_literal: true

require "test_helper"
require "support/reverted_trunk"
require "support/untagged_packages_test_case"

class ReleaseCommandUntaggedPackagesRevertedTest < UntaggedPackagesTestCase
  STANDING = BillingRepository::HELD
  REVERTED = STANDING.merge(tags: STANDING.fetch(:tags).except("invoice/v0.4.0"),
                            trunk: [*STANDING.fetch(:trunk), RevertedTrunk::REVERT],
                            messages: { RevertedTrunk::REVERT => RevertedTrunk.reverting(SHA) }).freeze

  def test_holds_the_package_whose_change_is_reverted_and_releases_the_other
    reverted("gems/invoice/lib/invoice.rb")
    run_packages

    assert_equal ["receipt/v1.3.0"], github.published.map(&:tag)
    assert_includes annotations, "so Cutter doesn't release invoice/v0.4.0 from 4f2a9c1"
  end

  def test_holds_every_package_for_a_file_outside_their_folders
    reverted("lib/shared.rb")
    run_packages

    assert_equal [[], 2], [github.published, annotations.scan("so Cutter doesn't release").size]
  end

  private

  def reverted(path)
    @github = FakeGitHub.new(**REVERTED, jobs: PASSED, changed: { SHA => [path] })
  end
end
