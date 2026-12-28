# frozen_string_literal: true

require "test_helper"
require "support/untagged_packages_test_case"
require "cutter/github/error"

class ReleaseCommandUntaggedPackagesFailureTest < UntaggedPackagesTestCase
  module OneRefused
    def publish_release(tag:, **)
      %w[invoice/v0.4.0].include?(tag) ? raise(Cutter::GitHub::Error.answered("POST /releases", 500)) : super
    end
  end

  def setup = github.extend(OneRefused)

  def test_releases_the_other_packages_when_github_fails_one_release
    assert_equal [0, ["receipt/v1.3.0"]], [run_packages, github.published.map(&:tag)]
  end

  def test_hands_on_the_releases_it_made
    run_packages

    assert_equal ["published=true\n", "record=true\n", "record-tag=receipt/v1.3.0\n"],
                 outputs.lines.grep(/\A(?:published|record|record-tag)=/)
  end
end
