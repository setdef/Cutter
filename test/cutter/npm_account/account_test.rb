# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/account"
require "support/fake_shell"

class NpmAccountAccountTest < Minitest::Test
  WANTS = { "code" => "EOTP", "authUrl" => "https://npm/auth/1" }.freeze
  Confirmation = Data.define(:said) do
    def code(_reply) = said
  end

  class Home
    # What the account did with the code, in order.
    attr_reader :done

    def initialize = @done = []

    def confirm(code) = @done << "keep #{code}"

    def forget = @done << "forget"
  end

  def initialize(name)
    super
    @home = Home.new
  end

  def test_asks_again_with_the_code_that_the_person_confirmed
    assert_equal [true, ["publish a", "publish a"], ["keep 123456", "forget"]], asked([WANTS, ""])
  end

  def test_asks_once_when_npm_wants_no_code
    assert_equal [true, ["publish a"], ["forget"]], asked([""])
  end

  def test_gives_the_answer_to_the_second_try
    refute asked([WANTS, { "code" => "E403" }]).first
  end

  private

  def asked(answers)
    shell = FakeShell.new({ "publish" => answers }).at("https://npm", @home)
    reply = Cutter::NpmAccount::Account.new(shell, Confirmation.new("123456")).ask("publish", "a")
    [reply.done?, shell.asked, @home.done]
  end
end
