# frozen_string_literal: true

require "test_helper"
require "stringio"
require "timeout"
require "support/loopback"
require "cutter/github/connection"

class GitHubConnectionTest < Minitest::Test
  SHORT = { open_timeout: 1, read_timeout: 0.1, write_timeout: 1 }.freeze

  def test_gives_up_on_a_server_that_never_answers
    Loopback.tcp_server do |port|
      connection = Cutter::GitHub::Connection.new("http://127.0.0.1:#{port}", "token", StringIO.new, timeouts: SHORT)

      # The outer limit is far past the read timeout, so that only a request
      # that ignores its read timeout reaches it, and fails with Timeout::Error.
      Timeout.timeout(5) do
        assert_equal "GET /repos/acme/invoice failed with Net::ReadTimeout",
                     assert_raises(Cutter::GitHub::Error) { connection.request("GET", "repos/acme/invoice") }.message
      end
    end
  end

  def test_fails_on_a_refused_connection_naming_the_request_and_the_errors_class
    port = Loopback.tcp_server { |open_port| open_port }
    # Windows answers a closed port only after its retries, so the connect
    # timeout is long.
    connection = Cutter::GitHub::Connection.new("http://127.0.0.1:#{port}", "token", StringIO.new,
                                                timeouts: SHORT.merge(open_timeout: 10))

    assert_equal "POST /repos/acme/invoice failed with Errno::ECONNREFUSED",
                 assert_raises(Cutter::GitHub::Error) { connection.request("POST", "repos/acme/invoice") }.message
  end

  def test_has_a_problem_without_a_token
    assert_match(/no GitHub token/, Cutter::GitHub::Connection.new("http://127.0.0.1", "", StringIO.new).problem)
  end

  def test_has_no_problem_with_a_token
    assert_nil Cutter::GitHub::Connection.new("http://127.0.0.1", "token", StringIO.new).problem
  end

  def test_waits_a_limited_time_for_every_part_of_a_request
    assert_equal %i[open_timeout read_timeout write_timeout], Cutter::GitHub::Connection::TIMEOUTS.keys
  end
end
