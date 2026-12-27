# frozen_string_literal: true

require "test_helper"
require "cutter/winget_account/setup"
require "cutter/winget_account/tasks"

class WinGetAccountTasksTest < Minitest::Test
  SETUP = Cutter::WinGetAccount::Setup.new(project: "acme/invoice", workflow: "ci.yml", environment: "winget",
                                           secret: "WINGET_TOKEN", account: "acme-bot", heard: true)
  # An account with no fork, which keeps that it made one.
  Account = Struct.new(:made) do
    def fork? = false

    def fork = self.made = true
  end

  FORKING = ->(account) { Cutter::WinGetAccount::Tasks.new(nil, SETUP, nil).to_a([], account).fetch(1) }

  def test_makes_the_fork_as_the_account
    account = Account.new(false)

    assert_nil FORKING.call(account).run
    assert account.made
  end
end
