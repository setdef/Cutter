# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/loopback"
require "cutter/github/connection"

class GitHubConnectionDroppedTest < Minitest::Test
  OK = "HTTP/1.1 200 OK\r\n"
  GZIP = "#{OK}Content-Encoding: gzip\r\nContent-Length: 4\r\n\r\ntext".freeze

  # The class each answer fails with, by the answer.
  ANSWERS = { "" => EOFError, "#{OK}Content-Length: 9\r\n\r\n{}" => EOFError,
              "secret\r\n\r\n" => Net::HTTPBadResponse, "#{OK}secret\r\n\r\n" => Net::HTTPBadResponse,
              "#{OK}Content-Length: some\r\n\r\n{}" => Net::HTTPHeaderSyntaxError,
              "#{OK}Server: a\rb\r\n\r\n{}" => ArgumentError, GZIP => Zlib::DataError }.freeze

  def initialize(name)
    super
    @log = StringIO.new
  end

  def test_fails_for_an_answer_that_is_cut_off_or_isnt_http_naming_the_errors_class
    messages = ANSWERS.keys.map { failure(it).message }

    assert_equal ANSWERS.values.map { "POST /x failed with #{it}" }, messages
  end

  def test_fails_when_the_server_breaks_the_tls_handshake
    assert_equal "POST /x failed with OpenSSL::SSL::SSLError", failure("HTTP/1.1 400 Bad\r\n\r\n", "https").message
  end

  def test_keeps_what_the_server_sent_out_of_the_error
    assert_nil failure("secret\r\n\r\n").cause
  end

  def test_fails_for_an_answer_with_no_body_where_it_reads_json
    Loopback.answering("HTTP/1.1 204 No Content\r\n\r\n") do |port|
      assert_equal "GitHub's answer to POST /x is not JSON",
                   assert_raises(Cutter::GitHub::Error) { post(port).json }.message
    end
  end

  private

  def failure(answer, scheme = "http")
    Loopback.answering(answer) do |port|
      assert_raises(Cutter::GitHub::Unanswered) { post(port, scheme) }
    end
  end

  def post(port, scheme = "http")
    # Net::HTTP sends a request that may be repeated, such as a GET, twice.
    Cutter::GitHub::Connection.new("#{scheme}://127.0.0.1:#{port}", "token", @log).request("POST", "x")
  end
end
