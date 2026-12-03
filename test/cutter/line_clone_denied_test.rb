# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "cutter/line_clone"

class LineCloneDeniedTest < Minitest::Test
  URL = "https://github.com/acme/invoice.git/"
  FORBIDDEN = "fatal: unable to access '#{URL}': The requested URL returned error: 403\n".freeze
  BAD_GATEWAY = "fatal: unable to access '#{URL}': The requested URL returned error: 502\n".freeze

  class Silent
    def run(*, **) = ""
  end

  class Remote
    def initialize(err)
      @refusal = Cutter::GitFailure.new("git fetch failed", stderr: err)
    end

    def fetch_lacking(*) = raise(@refusal)

    def branch = "release/1.0"
  end

  def self.fixes(err)
    Cutter::LineClone.new(Silent.new, Remote.new(err), "CHANGELOG.md", nil).fixes("refs/tags/v1.1.0")
  end

  def test_raises_a_denial_when_the_fetch_of_the_releases_commits_fails_for_want_of_access
    denied = assert_raises(Cutter::FetchDenied) { self.class.fixes(FORBIDDEN) }

    assert_equal "GitHub answered 403 to the fetch of release/1.0", denied.message
  end

  def test_leaves_a_fetch_that_failed_for_another_cause_a_failure_of_git
    failed = assert_raises(Cutter::GitFailure) { self.class.fixes(BAD_GATEWAY) }

    assert_equal [Cutter::GitFailure, "git fetch failed"], [failed.class, failed.message]
  end
end
