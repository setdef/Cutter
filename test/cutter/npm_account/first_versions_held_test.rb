# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountFirstVersionsHeldTest < NpmChannelTestCase
  APP = [{ name: "invoice", optionalDependencies: { "invoice-x64" => "0.4.0" } }, { name: "invoice-x64" }].freeze

  def test_holds_the_app_back_when_npm_refused_a_platform
    npm_has("invoice" => nil, "invoice-x64" => nil)
    built(*APP)
    npm_says("publish" => [{ "code" => "E403", "summary" => "403 Forbidden" }, ""])

    assert_equal ["invoice-x64: npm says: 403 Forbidden",
                  "invoice: Cutter held back invoice 0.4.0, since npm doesn't have invoice-x64, which it needs"],
                 connect
  end

  def test_publishes_no_package_that_npm_shows_only_to_some_accounts
    unpublished
    npm_says("view" => ['"invoice"'])

    assert_equal ["invoice: #{Cutter::NpmAccount::FirstVersions::RESTRICTED}"], connect
    assert_empty published
  end

  def test_publishes_nothing_when_npm_fails_to_say_whether_it_has_the_package
    unpublished
    npm_says("view" => [{ "summary" => "503 Service Unavailable" }])

    assert_equal ["invoice: npm says: 503 Service Unavailable"], connect
    assert_empty published
  end

  def test_publishes_no_package_that_states_another_repository
    unpublished(repository: "github:acme/other")

    assert_match(%r{\Ainvoice: invoice 0\.4\.0 doesn't state acme/invoice as its repository}, connect.first)
  end

  def test_says_that_the_run_built_no_package_of_a_name
    npm_has("invoice" => nil, "receipt" => nil)
    built({ name: "invoice" })

    assert_equal ["receipt: the run of your newest release built no package of that name"], connect("receipt")
  end

  def test_gets_no_artifact_for_packages_that_npm_has
    npm_has("invoice" => "1.0.0")
    connect("invoice")

    assert_empty published + hub.asked.grep(/download/)
  end

  private

  def unpublished(**stated)
    # The run of the newest release built invoice, which npm doesn't have.
    npm_has("invoice" => nil)
    built({ name: "invoice", **stated })
  end

  def published = asked.grep(/\Apublish/)
end
