# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm_account/confirmation"

class NpmAccountTypedCodeTest < Minitest::Test
  Console = Data.define(:err, :input)
  Reply = Data.define(:link)

  def test_asks_for_a_code_when_npm_gives_no_link
    err = StringIO.new
    confirmation = Cutter::NpmAccount::Confirmation.new("https://npm", Console.new(err, StringIO.new("123456\n")))

    assert_equal ["123456", "npm asks for a code of your authenticator app: "],
                 [confirmation.code(Reply.new("")), err.string]
  end
end
