# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm_account/home"
require "cutter/npm_account/stay"
require "support/fake_shell"

class NpmAccountOldNpmTest < Minitest::Test
  STAY = lambda do |version|
    shell = FakeShell.new({}, version:).at("https://npm", Cutter::NpmAccount::Home.new)
    Cutter::NpmAccount::Stay.new(shell, StringIO.new)
  end

  def test_refuses_an_npm_without_npm_trust
    error = assert_raises(Cutter::CommandLine::Refusal) { STAY.call("11.14.9") }

    assert_equal "found npm 11.14.9, and needs 11.15.0 or later; run npm install --global npm", error.message
  end

  def test_takes_every_npm_from_then_on
    %w[11.15.0 12.0.1].each { assert_equal Cutter::NpmAccount::Stay::KEPT, STAY.call(it).note }
  end
end
