# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandTest < CommandTestCase
  def test_succeeds_when_it_publishes
    assert_equal 0, run_with
  end

  def test_sets_the_outputs_of_what_it_published
    run_with

    assert_equal "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\npublished=true\nrecord=true\n", outputs
  end

  def test_says_in_the_summary_what_it_published
    run_with

    assert_equal "Published the release v0.4.0 of #{SHA}.\n", summary
  end

  def test_titles_the_release_with_its_title
    run_with

    assert_equal ["Invoice 0.4.0"], github.published.map(&:title)
  end

  def test_titles_the_release_with_the_repositorys_name_when_no_title_is_given
    run_with("CUTTER_TITLE" => "")

    assert_equal ["invoice 0.4.0"], github.published.map(&:title)
  end
end
