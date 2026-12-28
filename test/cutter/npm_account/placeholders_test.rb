# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountPlaceholdersTest < NpmChannelTestCase
  def test_puts_a_placeholder_of_a_package_that_npm_doesnt_have
    npm_has("invoice" => nil)
    connect("invoice")

    assert_match(/\Apublish \S+ --access public --tag latest\z/, asked.find { it.start_with?("publish") })
  end

  def test_sends_a_scopes_placeholder_to_npm_whatever_the_persons_settings_say
    npm_has("@acme/invoice" => nil)
    connect("@acme/invoice")

    assert_includes asked.find { it.start_with?("publish") }, "--@acme:registry=#{stand_in.url}"
  end

  def test_puts_no_placeholder_of_a_package_that_npm_has
    npm_has("invoice" => "1.0.0")
    connect("invoice")

    assert_empty asked.grep(/\Apublish/)
  end

  def test_puts_no_placeholder_of_a_package_that_npm_shows_only_to_some_accounts
    npm_has("@acme/invoice" => nil)
    npm_says("view" => ['"@acme/invoice"'])

    assert_equal ["@acme/invoice: #{Cutter::NpmAccount::Placeholders::RESTRICTED}"], connect("@acme/invoice")
    assert_empty asked.grep(/\A(publish|trust)/)
  end

  def test_puts_no_placeholder_when_npm_fails_to_say_whether_it_has_the_package
    npm_has("invoice" => nil)
    npm_says("view" => [{ "summary" => "503 Service Unavailable" }])

    assert_equal ["invoice: npm says: 503 Service Unavailable"], connect("invoice")
    assert_empty asked.grep(/\Apublish/)
  end
end
