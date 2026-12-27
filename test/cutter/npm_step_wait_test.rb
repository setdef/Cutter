# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepWaitTest < NpmTestCase
  # A main package and its platform's for each of two packages of a repository.
  CLI = "@acme/receipt-linux-x64"
  RECEIPT = "@acme/receipt"
  PACKAGES = {
    "invoice/main.tgz" => TARBALL.call(MAIN, "0.4.0", optionalDependencies: { LINUX => "0.4.0" }),
    "invoice/linux.tgz" => TARBALL.call(LINUX, "0.4.0"),
    "receipt/main.tgz" => TARBALL.call(RECEIPT, "1.0.0", optionalDependencies: { CLI => "1.0.0" }),
    "receipt/linux.tgz" => TARBALL.call(CLI, "1.0.0")
  }.freeze
  TWO = { "invoice/" => "invoice/v0.4.0", "receipt/" => "receipt/v1.0.0" }.freeze
  # A main package that needs one that needs another.
  CHAIN = { "main.tgz" => TARBALL.call(MAIN, "0.4.0", dependencies: { LINUX => "0.4.0" }),
            "linux.tgz" => TARBALL.call(LINUX, "0.4.0", dependencies: { MAC => "0.4.0" }),
            "mac.tgz" => TARBALL.call(MAC, "0.4.0") }.freeze

  def test_publishes_every_platforms_package_before_it_looks_for_any
    assert_events "publish #{LINUX}", "publish #{MAC}", "look #{LINUX}", "look #{MAC}", "publish #{MAIN}"
  end

  def test_waits_once_for_the_packages_of_every_release
    npm_with(trusted: [MAIN, LINUX, CLI, RECEIPT])
    built(PACKAGES)

    publish(TWO)

    assert_equal ["publish #{LINUX}", "publish #{CLI}", "look #{LINUX}", "look #{CLI}", "publish #{MAIN}",
                  "publish #{RECEIPT}"], npm.events
  end

  def test_says_once_what_it_waits_for
    npm_with(late: { MAC => 3 })
    publish

    assert_equal "Cutter: waiting up to 60 minutes for npm to show #{LINUX} 0.4.0 and #{MAC} 0.4.0\n", log.string
  end

  def test_looks_only_for_the_packages_that_npm_hasnt_shown
    npm_with(late: { MAC => 2 })
    looked = events

    assert_equal([1, 3], [LINUX, MAC].map { looked.count("look #{it}") })
    assert_equal "publish #{MAIN}", looked.last
  end

  def test_waits_once_for_each_layer_of_a_deeper_tree
    built(CHAIN)

    one_by_one = [MAC, LINUX].flat_map { ["publish #{it}", "look #{it}"] }

    assert_events(*one_by_one, "publish #{MAIN}")
  end

  private

  def assert_events(*expected) = assert_equal(expected, events)

  def events
    publish
    npm.events
  end
end
