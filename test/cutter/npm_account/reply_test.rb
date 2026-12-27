# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/reply"

class NpmAccountReplyTest < Minitest::Test
  # What npm 11.20 writes with --json, for a list of two publishers and for a
  # second factor that it wants.
  LIST = "\n{\n  \"id\": \"u1\",\n  \"permissions\": [\n    \"createPackage\"\n  ]\n}\n\n{\n  \"id\": \"u2\"\n}\n\n"
  WANTS = <<~JSON
    {
      "error": {
        "code": "EOTP",
        "summary": "This operation requires a one-time password.\\nmore",
        "authUrl": "https://npm/auth/1",
        "doneUrl": "https://npm/done"
      }
    }
  JSON
  WANTED = Cutter::NpmAccount::Reply.new(WANTS, "", false)
  DONE = Cutter::NpmAccount::Reply.new("", "", true)

  def test_reads_each_object_that_npm_writes
    assert_equal(%w[u1 u2], Cutter::NpmAccount::Reply.new(LIST, "", true).documents.map { it["id"] })
  end

  def test_reads_the_links_of_a_second_factor
    assert_equal ["EOTP", "https://npm/auth/1", "https://npm/done"], [WANTED.code, WANTED.link, WANTED.result]
  end

  def test_gives_the_first_line_of_what_npm_says_is_wrong
    assert_equal "npm says: This operation requires a one-time password.", WANTED.problem
  end

  def test_knows_a_package_that_npm_doesnt_have
    missing = Cutter::NpmAccount::Reply.new("{\n  \"error\": {\"code\": \"E404\"}\n}", "", false)

    assert_equal [true, false, false], [missing, WANTED, DONE].map(&:missing?)
  end

  def test_has_no_problem_and_no_code_once_npm_did_it
    assert_equal [nil, "", true], [DONE.problem, DONE.code, DONE.done?]
  end
end
