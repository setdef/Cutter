# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_packages_test_case"

class VersionCommitPackagesHoldTest < VersionPackagesTestCase
  include IssueChanges

  module NoInvoice
    def file(path, commit)
      raise Cutter::GitHub::Error, "GitHub answered 500" if [VersionPackagesTestCase::INVOICE_GEM].include?(path)

      super
    end
  end

  WRITTEN = ["chore: write receipt/v1.3.0 into the version files"].freeze

  def test_writes_the_other_package_while_a_tag_holds_one
    tagged_before(version("1.2.0"))
    write

    assert_equal WRITTEN, pushed
  end

  def test_releases_the_other_package_while_a_tag_holds_one
    tagged_before(version("1.3.0"))
    run_packages(["receipt/v1.3.0"])

    assert_equal ["receipt/v1.3.0"], github.published.map(&:tag)
  end

  def test_writes_the_other_package_and_files_an_issue_for_one_whose_file_has_no_version
    stating("module Invoice\nend\n")
    write

    assert_equal [WRITTEN, ["Cutter can't finish the release of `invoice/v0.4.0`"]], [pushed, filed_titles]
  end

  def test_writes_the_other_package_when_github_fails_to_give_a_file_of_one
    github.extend(NoInvoice)
    write

    assert_equal [WRITTEN, true],
                 [pushed,
                  annotations.include?("GitHub answered 500; a later run for trunk releases what this one left")]
  end

  private

  def tagged_before(receipt)
    # A tag with no release on the run's commit, which the run for that tag
    # may release, holds back the package.
    stating(version("0.3.2"), receipt, tags: { "invoice/v0.3.9" => SHA })
  end
end
