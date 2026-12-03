# frozen_string_literal: true

require "test_helper"
require "cutter/fetch_answer"
require "cutter/git"

class FetchAnswerTest < Minitest::Test
  # The lines are git's, as git 2.54.0 wrote them on standard error for a fetch
  # that a server answered with each status, with the URL of a GitHub
  # repository in place of the test server's.
  URL = "https://github.com/acme/invoice.git/"
  UNAUTHORIZED = "fatal: Authentication failed for '#{URL}'\n".freeze
  FORBIDDEN = "fatal: unable to access '#{URL}': The requested URL returned error: 403\n".freeze
  MISSING = "fatal: repository '#{URL}' not found\n".freeze

  def self.denied(err) = Cutter::FetchAnswer.new(err, "trunk").denied

  def test_finds_a_fetch_denied_when_githubs_answer_said_the_token_is_no_good
    assert_equal "GitHub answered 401 to the fetch of trunk", self.class.denied(UNAUTHORIZED)
  end

  def test_finds_a_fetch_denied_when_githubs_answer_said_the_token_may_not_read
    assert_equal "GitHub answered 403 to the fetch of trunk", self.class.denied(FORBIDDEN)
  end

  def test_finds_a_fetch_denied_when_githubs_answer_said_there_is_no_such_repository
    assert_equal "GitHub answered 404 to the fetch of trunk", self.class.denied(MISSING)
  end

  def test_finds_a_denial_when_curl_adds_the_reason_phrase_to_the_status
    err = "fatal: unable to access '#{URL}': The requested URL returned error: 403 Forbidden\n"

    assert_equal "GitHub answered 403 to the fetch of trunk", self.class.denied(err)
  end

  def test_finds_a_denial_in_the_request_that_follows_the_first
    err = "error: RPC failed; HTTP 403 curl 22 The requested URL returned error: 403\n" \
          "fatal: expected flush after ref listing\n"

    assert_equal "GitHub answered 403 to the fetch of trunk", self.class.denied(err)
  end

  def test_names_the_branch_it_fetched
    denied = Cutter::FetchAnswer.new(MISSING, "release/1.0").denied

    assert_equal "GitHub answered 404 to the fetch of release/1.0", denied
  end

  def test_reads_what_a_failure_of_git_kept_of_its_standard_error
    failure = Cutter::GitFailure.new("git fetch failed", stderr: FORBIDDEN)

    assert_equal "GitHub answered 403 to the fetch of trunk", Cutter::FetchAnswer.after(failure, "trunk").denied
  end

  def test_never_holds_gits_other_words
    err = "#{FORBIDDEN}fatal: this is anything else git said\n"

    refute_includes self.class.denied(err), "anything"
  end
end
