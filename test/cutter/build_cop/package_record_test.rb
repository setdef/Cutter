# frozen_string_literal: true

require "test_helper"
require "support/refusal_test_case"

class BuildCopPackageRecordTest < RefusalTestCase
  def test_reports_the_record_of_a_packages_release
    assert_reported(commit("record", "chore: record ferro-url/v0.3.0 in the changelog"),
                    "it is the commit that records a release in the changelog")
  end

  def test_reverts_a_commit_whose_subject_has_a_space_before_the_version
    assert_reverted(commit("mention", "chore: record the v0.4.0 in the changelog"))
  end
end
