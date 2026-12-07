# frozen_string_literal: true

require "test_helper"
require "support/untagged_packages_test_case"

class ReleaseCommandUntaggedPackagesHoldTest < UntaggedPackagesTestCase
  def test_holds_back_every_package_when_the_artifact_holds_a_file_under_no_tag_prefix
    run_packages(FILES.merge("README.txt" => "notes"))

    assert_released_nothing_and_warns("the artifact release holds README.txt, which is under no package's tag " \
                                      "prefix: put each package's files in a folder of the artifact named by its " \
                                      "tag prefix")
  end

  def test_holds_back_a_package_whose_files_are_missing_and_releases_the_other
    run_packages(FILES.except("receipt/receipt-1.3.0.gem"))

    assert_equal [["invoice/v0.4.0"], "::warning::the artifact release holds no file under receipt/\n"],
                 [github.published.map(&:tag), annotations]
  end

  def test_says_once_that_the_run_uploaded_no_artifact
    run_packages({})

    assert_released_nothing_and_warns("this run uploaded no artifact named release")
  end

  def test_releases_no_package_when_another_job_of_the_run_failed
    held(**BillingRepository::HELD, tags: BillingRepository::HELD.fetch(:tags).except("invoice/v0.4.0"),
                                    jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])
    run_packages

    assert_equal [[], [], "published=false\nrecord=false\n"],
                 [github.created, github.published, outputs.lines.last(2).join]
  end
end
