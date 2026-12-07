# frozen_string_literal: true

require "test_helper"
require "support/releases_output"
require "support/untagged_test_case"

class ReleaseCommandUntaggedOutputsTest < UntaggedTestCase
  def test_goes_on_to_record_the_release_it_published
    run_untagged

    assert_equal "published=true\nrecord=true\n#{ReleasesOutput.line('v0.4.0')}record-tag=v0.4.0\n" \
                 "record-commit=#{SHA}\n", outputs.lines.last(5).join
  end

  def test_says_in_the_summary_that_it_published_the_release_as_a_run_for_its_tag_would
    run_untagged

    assert_equal "Published the release v0.4.0 of #{SHA}.", summary.lines.last.chomp
  end

  def test_releases_nothing_while_releases_without_a_tag_are_off
    run_untagged({ "CUTTER_RELEASE_WITHOUT_TAG" => "false" })

    assert_equal [[], [], "published=false\nrecord=false\n"],
                 [github.created, github.published, outputs.lines.last(2).join]
  end
end
