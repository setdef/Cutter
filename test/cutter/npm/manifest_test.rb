# frozen_string_literal: true

require "test_helper"
require "cutter/npm/manifest"

class NpmManifestTest < Minitest::Test
  STATED = { "name" => "@acme/invoice", "version" => "0.4.0" }.freeze
  NEEDS = { "optionalDependencies" => { "@acme/invoice-linux-x64" => "0.4.0", "fsevents" => "^2.3.0" },
            "dependencies" => { "@acme/money" => "0.4.0" } }.freeze
  REFUSED = [[], { "name" => "Invoice", "version" => "1.0.0" }, STATED.merge("name" => "@acme"),
             STATED.merge("name" => ".invoice"), STATED.merge("name" => "a\nb"), STATED.except("version")].freeze

  MANIFEST = ->(more) { Cutter::Npm::Manifest.new(STATED.merge(more)) }

  def test_needs_each_package_it_requires_at_exactly_its_version
    assert_equal ["@acme/money", "@acme/invoice-linux-x64"], MANIFEST.call(NEEDS).needs
  end

  def test_needs_nothing_when_it_is_a_plain_package
    assert_empty MANIFEST.call({}).needs
  end

  def test_refuses_what_npm_takes_for_no_package
    REFUSED.each { |document| assert_raises(Cutter::Npm::Unreadable) { Cutter::Npm::Manifest.new(document) } }
  end

  def test_refuses_text_that_is_no_json
    assert_equal "holds a package.json that is no JSON",
                 assert_raises(Cutter::Npm::Unreadable) { Cutter::Npm::Manifest.read("{") }.message
  end
end
