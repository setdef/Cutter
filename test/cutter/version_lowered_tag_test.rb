# frozen_string_literal: true

require "test_helper"
require "support/lowered_test_case"

class VersionLoweredTagTest < LoweredTestCase
  class Unfetched < FakeCheckout
    def past(*) = raise(Cutter::GitFailure, "git fetch failed")
  end

  # A tag, v0.4.0, whose tree has a page that Cutter wrote 0.3.3 into, and
  # one that a person has put right since.
  WRITES = "chore: write v0.3.3 into the version files"
  FILES = { "docs/a.md" => { RELEASED => "0.3.2", WROTE => "0.3.3", LAST => "0.4.0" },
            "docs/b.md" => { RELEASED => "0.3.2", WROTE => "0.3.3" } }.freeze

  def test_releases_the_tag_and_lists_the_place_it_left
    past(FILES, settings: PLACES, messages: { WROTE => WRITES })

    assert_equal ["v0.4.0"], github.published.map(&:tag)
    assert_includes summary, "The tree of v0.4.0 still states a version that Cutter wrote before: docs/b.md " \
                             "states 0.3.3 on line 1."
  end

  def test_says_nothing_of_a_version_that_a_person_wrote
    past(FILES, settings: PLACES, messages: {})

    refute_includes summary, "docs/b.md"
  end

  def test_releases_the_tag_when_git_fails
    past(FILES, settings: PLACES)
    @checkout = Unfetched.new({})
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
    assert_includes summary, "Cutter can't tell whether the tagged tree still states a version that it wrote: git " \
                             "fetch failed"
  end

  private

  def run_untagged
    @github = FakeGitHub.new(**InvoiceRepository::HELD, trunk: shas, jobs: PASSED, files: github.known)
    run_with
  end
end
