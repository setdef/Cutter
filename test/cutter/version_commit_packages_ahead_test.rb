# frozen_string_literal: true

require "test_helper"
require "support/version_packages_test_case"

class VersionCommitPackagesAheadTest < VersionPackagesTestCase
  HIGHER = "::notice::#{INVOICE_GEM} states 1.0.0, higher than 0.4.0, which this run previews as invoice/v0.4.0, " \
           "so Cutter writes nothing into the version files at 4f2a9c1 and releases nothing from 4f2a9c1 as " \
           "invoice/v0.4.0: it lowers only a version that it wrote, " \
           "and never below one that a person wrote. To release invoice/v0.4.0, write 0.4.0 there\n".freeze

  def test_writes_the_other_package_and_says_why_it_leaves_the_one_whose_file_is_higher
    stating(version("1.0.0"))
    run_untagged({}, record: { tags: [] })

    assert_equal [["chore: write receipt/v1.3.0 into the version files"], true],
                 [checkout.pushed.map(&:message), annotations.include?(HIGHER)]
  end
end
