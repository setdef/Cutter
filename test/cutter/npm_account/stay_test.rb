# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountStayTest < NpmChannelTestCase
  def test_logs_a_stranger_in_and_out_again_and_says_so_before
    npm_has("invoice" => nil)
    npm_says("whoami" => [{ "code" => "ENEEDAUTH" }])

    assert_includes plan("invoice").notes, Cutter::NpmAccount::Stay::LOGIN
    connect("invoice")

    assert_equal %w[whoami whoami login logout], asked.grep(/\A(whoami|log)/)
  end

  def test_leaves_the_login_of_a_person_who_has_one
    npm_has("invoice" => nil)

    assert_includes plan("invoice").notes, Cutter::NpmAccount::Stay::KEPT
    connect("invoice")

    assert_equal %w[whoami whoami], asked.grep(/\A(whoami|log)/)
  end
end
