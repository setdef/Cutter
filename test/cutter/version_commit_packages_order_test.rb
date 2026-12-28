# frozen_string_literal: true

require "test_helper"
require "support/mixed_packages_test_case"

class VersionCommitPackagesOrderTest < MixedPackagesTestCase
  LATER = "5b0c1d2#{'0' * 33}".freeze

  class WatchedCheckout < FakeCheckout
    # What the run had published by the time it fetched trunk's tip.
    attr_reader :published_first

    def initialize(files, github)
      super(files)
      @github = github
    end

    def fetch
      @published_first = @github.published.map(&:tag)
      super
    end
  end

  def test_releases_before_it_writes
    @checkout = WatchedCheckout.new(STATED, github)
    release

    assert_equal ["receipt/v1.3.0"], checkout.published_first
  end

  def test_hands_on_the_release_when_git_fails_to_fetch_for_the_other
    unfetched
    release

    assert_equal ["published=true\n", "record=true\n", "record-tag=receipt/v1.3.0\n"],
                 outputs.lines.grep(/\A(?:published|record|record-tag)=/)
  end

  def test_leaves_the_other_to_a_later_run_that_releases_nothing_twice
    after_a_stopped_run
    release("GITHUB_SHA" => LATER)

    assert_equal [WRITTEN, []], [pushed, released]
  end

  private

  def after_a_stopped_run
    # The run for 4f2a9c1 published receipt/v1.3.0 and ended there, and
    # somebody pushed another commit.
    held = BillingRepository::HELD
    both = files(STATED).flat_map { |(path, at), text| [[[path, at], text], [[path, at.sub(SHA, LATER)], text]] }
    @github = FakeGitHub.new(**self.class.state(both.to_h, "receipt/v1.3.0" => SHA),
                             trunk: [*held.fetch(:trunk), LATER], releases: [*held.fetch(:releases), "receipt/v1.3.0"])
  end
end
