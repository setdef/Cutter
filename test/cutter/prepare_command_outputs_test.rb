# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandOutputsTest < PrepareTestCase
  def test_gives_the_other_jobs_the_commit_and_its_version_number
    assert_equal 0, prepare
    assert_equal({ "commit" => checkout.tip, "version" => "0.4.0", "versions" => '{"":"0.4.0"}', "kept" => "true" },
                 outputs)
  end

  def test_keeps_the_commit_and_its_tag_for_the_release_job
    prepare

    assert_equal({ "commit" => checkout.tip, "tags" => ["v0.4.0"] }, ran.note)
  end

  def test_keeps_nothing_for_the_release_job_when_there_is_nothing_to_release
    held({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })
    prepare

    assert_nil ran.note
  end
end
