# frozen_string_literal: true

require "test_helper"
require "support/waiting_gems_test_case"

class WaitingGemsReleasesTest < WaitingGemsTestCase
  LIST = "GET #{GemReleaseAnswers::OWN}/releases?per_page=100".freeze

  def test_asks_for_the_list_of_releases_alone_without_a_gem_among_their_files
    github.list(GemReleaseAnswers.release("v0.4.0", 3, "invoice.tar.gz"))
    look

    assert_equal [LIST], asked
  end

  def test_looks_at_releases_of_the_last_three_days_alone
    github.list(GemReleaseAnswers.release("v0.4.0", 73))
    look

    assert_equal [LIST], asked
  end

  def test_still_looks_at_a_release_older_than_the_two_days_the_job_tries_for
    github.release(hours: 49)
    look

    assert_equal 1, reruns.size
  end

  def test_warns_and_goes_on_when_github_fails
    stand_in.on(LIST, {}, 500)
    look

    assert_includes warned, "a later run of the build cop looks again at the releases whose gems wait"
  end
end
