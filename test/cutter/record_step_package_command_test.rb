# frozen_string_literal: true

require "test_helper"
require "support/package_record_test_case"

class RecordStepPackageCommandTest < PackageRecordTestCase
  def test_runs_the_record_command_with_the_versions_prefix_and_changelog_of_each_package
    record_each

    assert_equal [{ "CUTTER_VERSION" => "0.4.0", "CUTTER_PREVIOUS_VERSION" => "0.3.2",
                    "CUTTER_TAG_PREFIX" => "invoice/", "CUTTER_CHANGELOG" => INVOICE },
                  { "CUTTER_VERSION" => "1.3.0", "CUTTER_PREVIOUS_VERSION" => "1.2.0",
                    "CUTTER_TAG_PREFIX" => "receipt/", "CUTTER_CHANGELOG" => RECEIPT }], command.runs
  end
end
