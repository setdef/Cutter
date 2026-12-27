# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/reason"

class NpmAccountReasonTest < Minitest::Test
  # What npm 11.20 writes on standard error for a host that isn't there.
  ERR = <<~TEXT
    npm warn Unknown env config "old". This will stop working in the next major version of npm.
    npm error code ENOTFOUND
    npm error syscall getaddrinfo
    npm error errno ENOTFOUND
    npm error network request to https://npm/invoice failed, reason: getaddrinfo ENOTFOUND npm
    npm error network This is a problem related to network connectivity.
    npm error A complete log of this run can be found in: /home/ada/.npm/_logs/debug-0.log
  TEXT
  SAID = ->(summary, err) { Cutter::NpmAccount::Reason.new(summary, err).to_s }

  def test_gives_the_first_line_of_npms_summary
    assert_equal "npm says: 403 Forbidden", SAID.call("403 Forbidden\nmore", ERR)
  end

  def test_gives_the_reason_from_standard_error_when_there_is_no_summary
    assert_equal "npm says: network request to https://npm/invoice failed, reason: getaddrinfo ENOTFOUND npm",
                 SAID.call("", ERR)
  end

  def test_gives_what_the_computer_says_of_an_npm_that_cant_start
    assert_equal "npm says: env: node: No such file or directory",
                 SAID.call("", "env: node: No such file or directory\n")
  end

  def test_says_that_npm_gave_no_reason
    assert_equal Cutter::NpmAccount::Reason::SILENT, SAID.call("", "\nnpm error code 1\n")
  end

  def test_holds_no_more_than_300_characters_of_npms_words
    assert_equal 310, SAID.call("a" * 301, "").size
  end
end
