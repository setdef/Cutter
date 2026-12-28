# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountFirstVersionsTest < NpmChannelTestCase
  APP = [{ name: "invoice", optionalDependencies: { "invoice-x64" => "0.4.0" } }, { name: "invoice-x64" }].freeze

  def test_publishes_the_package_that_the_run_of_the_newest_release_built
    unpublished

    assert_equal ["invoice: npm trusts ci.yml to publish it"], connect
    assert_match(%r{\Apublish /\S+/invoice\.tgz --access public --tag latest --provenance=false\z}, published.first)
    assert_match(%r{\Arun download 77 --repo acme/invoice --name npm-packages --dir }, hub.asked.grep(/download/).last)
  end

  def test_publishes_the_platforms_of_an_app_before_the_app
    npm_has("invoice" => nil, "invoice-x64" => nil)
    built(*APP)
    connect

    assert_equal(%w[invoice-x64.tgz invoice.tgz], published.map { File.basename(it.split.fetch(1)) })
  end

  def test_sends_a_scopes_package_to_npm_whatever_the_persons_settings_say
    npm_has("@acme/invoice" => nil)
    built({ name: "@acme/invoice" })
    connect

    assert_includes published.first, "--@acme:registry=#{stand_in.url}"
  end

  private

  def unpublished(**stated)
    # The run of the newest release built invoice, which npm doesn't have.
    npm_has("invoice" => nil)
    built({ name: "invoice", **stated })
  end

  def published = asked.grep(/\Apublish/)
end
