# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/clone"
require "cutter/checkout"

class BuildCopCloneFetchTest < Minitest::Test
  LATER = "a" * 40
  COMMIT = "b" * 40
  URL = "https://github.com/acme/invoice.git/"
  FORBIDDEN = "fatal: unable to access '#{URL}': The requested URL returned error: 403\n".freeze
  BAD_GATEWAY = "fatal: unable to access '#{URL}': The requested URL returned error: 502\n".freeze

  class Checkout < Cutter::Checkout
    def initialize(err)
      super(nil, "", nil)
      @err = err
    end

    def branch = "trunk"

    def fetch(*, **) = raise(Cutter::GitFailure.new("git fetch failed", stderr: @err))
  end

  def self.fetching(err, ask, *) = Cutter::BuildCop::Clone.new(Checkout.new(err), nil).public_send(ask, *)

  def test_raises_a_denial_when_a_revert_cant_fetch_for_want_of_access
    denied = assert_raises(Cutter::FetchDenied) { self.class.fetching(FORBIDDEN, :revert, COMMIT, "revert: x") }

    assert_equal "GitHub answered 403 to the fetch of trunk", denied.message
  end

  def test_leaves_a_fetch_that_failed_for_another_cause_a_failure_of_git
    failed = assert_raises(Cutter::GitFailure) { self.class.fetching(BAD_GATEWAY, :revert, COMMIT, "revert: x") }

    assert_equal [Cutter::GitFailure, "git fetch failed"], [failed.class, failed.message]
  end

  def test_raises_a_denial_when_a_check_for_a_revert_cant_fetch_for_want_of_access
    denied = assert_raises(Cutter::FetchDenied) { self.class.fetching(FORBIDDEN, :undoes?, LATER, COMMIT) }

    assert_equal "GitHub answered 403 to the fetch of trunk", denied.message
  end
end
