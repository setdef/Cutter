# frozen_string_literal: true

require "json"
require "test_helper"
require "support/connect_test_case"

class ConnectJsonTest < ConnectTestCase
  def test_writes_one_document_and_tells_the_person_on_standard_error
    channel({ "a" => "npm answered 403", "b" => nil })
    status, out, err = connect("canned", "--json")

    assert_equal [1, { "channel" => "canned", "project" => "acme/invoice",
                       "packages" => [package("a", false, "npm answered 403"), package("b", true, nil)],
                       "next" => ["Run it again."] }], [status, JSON.parse(out)]
    assert_includes err, "a: npm answered 403\n"
  end

  private

  def package(name, done, problem)
    { "package" => name, "todo" => "trust the workflow", "done" => done, "problem" => problem }
  end
end
