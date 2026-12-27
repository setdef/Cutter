# frozen_string_literal: true

require "test_helper"
require "support/npm_registry_test_case"

class NpmRegistryTest < NpmRegistryTestCase
  VERSION = "GET /@acme%2finvoice/0.4.0"
  Built = Data.define(:integrity)

  def test_finds_the_integrity_of_a_version
    stand_in.on(VERSION, { "version" => "0.4.0", "dist" => { "integrity" => "sha512-a" } })

    held = registry.find("@acme/invoice", "0.4.0")

    assert_equal([true, false], %w[sha512-a sha512-b].map { held.holds?(Built.new(it)) })
  end

  def test_finds_nothing_of_a_version_npm_doesnt_have
    stand_in.on(VERSION, {}, 404)

    refute_predicate registry.find("@acme/invoice", "0.4.0"), :there?
  end

  def test_says_each_request_before_it_makes_it
    stand_in.on(VERSION, {}, 404)

    assert_equal("Cutter: GET #{stand_in.url}/@acme%2finvoice/0.4.0
",
                 registry.find("@acme/invoice", "0.4.0").then { log.string })
  end

  def test_finds_the_trusted_publishers_that_versions_came_from
    published = { "_npmUser" => { "trustedPublisher" => { "id" => "github", "oidcConfigId" => "u1" } } }
    stand_in.on("GET /invoice?write=true",
                { "versions" => { "0.0.0-setup" => {}, "0.1.0" => published, "0.2.0" => published } })

    assert_equal ["u1"], registry.publishers("invoice")
  end
end
