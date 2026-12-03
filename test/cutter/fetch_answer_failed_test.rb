# frozen_string_literal: true

require "test_helper"
require "cutter/fetch_answer"

class FetchAnswerFailedTest < Minitest::Test
  # The lines are git's, as git 2.54.0 wrote them for a fetch that failed for
  # a cause that a later run may not meet again.
  URL = "https://github.com/acme/invoice.git/"

  def self.denied(err) = Cutter::FetchAnswer.new(err, "trunk").denied

  def test_finds_nothing_denied_in_an_answer_that_a_later_run_may_see_otherwise
    [502, 503, 408, 429, 500].each do |status|
      err = "fatal: unable to access '#{URL}': The requested URL returned error: #{status}\n"

      assert_nil self.class.denied(err), status
    end
  end

  def test_finds_nothing_denied_when_git_never_reached_github
    err = "fatal: unable to access '#{URL}': Could not resolve host: github.com\n"

    assert_nil self.class.denied(err)
  end

  def test_finds_nothing_denied_when_git_failed_without_saying_why
    assert_nil self.class.denied("")
  end

  def test_reads_no_line_a_remote_wrote
    err = "remote: fatal: repository 'x' not found\nremote: Authentication failed for 'x'\n"

    assert_nil self.class.denied(err)
  end

  def test_finds_nothing_denied_in_an_error_that_didnt_come_from_git
    assert_nil Cutter::FetchAnswer.after(RuntimeError.new("boom"), "trunk").denied
  end
end
