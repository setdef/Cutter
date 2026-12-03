# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedTest < UntaggedTestCase
  def test_tags_the_commit_with_an_annotated_tag_of_the_version
    run_untagged

    assert_equal [FakeGitHub::Created.new("v0.4.0", SHA, "v0.4.0", :run)], github.created
  end

  def test_publishes_the_release_of_the_tag_with_the_runs_files
    status = run_untagged

    assert_equal [0, "v0.4.0", "Invoice 0.4.0"], [status, *github.published.map { [it.tag, it.title] }.first]
  end

  def test_tags_the_commit_before_it_publishes
    run_untagged

    assert_operator github.requests.index(github.created.first), :<, github.requests.index(github.published.first)
  end

  def test_goes_on_to_record_the_release_it_published
    run_untagged

    assert_match(/published=true\nrecord=true\nrecord-tag=v0.4.0\nrecord-commit=#{SHA}\n\z/o, outputs)
  end

  def test_says_in_the_summary_that_it_published_the_release
    run_untagged

    assert_equal "Published the release v0.4.0 of #{SHA}, from this run for trunk.", summary.lines.last.chomp
  end

  def test_publishes_from_a_tag_of_the_version_on_the_commit_and_makes_none
    held(tags: InvoiceRepository::HELD.fetch(:tags))
    run_untagged

    assert_equal [[], ["v0.4.0"]], [github.created, github.published.map(&:tag)]
  end

  def test_releases_a_projects_first_version
    held(tags: {}, releases: [])
    run_untagged({}, record: { tags: ["v0.1.0"] })

    assert_equal [["v0.1.0"], ["v0.1.0"]], [github.created.map(&:tag), github.published.map(&:tag)]
  end

  def test_releases_nothing_while_releases_without_a_tag_are_off
    run_untagged({ "CUTTER_RELEASE_WITHOUT_TAG" => "false" })

    assert_equal [[], [], "published=false\nrecord=false\n"],
                 [github.created, github.published, outputs.lines.last(2).join]
  end
end
