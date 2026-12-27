# frozen_string_literal: true

require "open3"
require "test_helper"
require "support/child_ruby"
require "support/decoy_gems"

class ChildRubyTest < Minitest::Test
  def test_loads_the_default_gems_the_scripts_use
    _, error, status = ChildRuby.capture({}, "-e", 'require "json"; require "net/http"', stdin_data: "")

    assert_equal "", error
    assert_predicate status, :success?
  end

  def test_loads_openssl_with_no_certificates_named
    # A test process that has loaded openssl hands its children these.
    unnamed = { "SSL_CERT_FILE" => nil, "SSL_CERT_DIR" => nil }
    _, error, status = ChildRuby.capture(unnamed, "-e", 'require "openssl"', stdin_data: "")

    assert_equal "", error
    assert_predicate status, :success?
  end

  def test_cannot_load_a_gem_in_the_default_gem_folder_of_the_ruby
    _, error, status = ChildRuby.capture({}, "-e", 'require "webrick"', stdin_data: "")

    assert_includes error, "cannot load such file -- webrick"
    refute_predicate status, :success?
  end

  def test_cannot_load_a_gem_in_a_folder_the_gem_variables_name
    DecoyGems.open do |gems|
      _, error, status = ChildRuby.capture(gems.variables, "-e", DecoyGems::REQUIRE, stdin_data: "")

      assert_includes error, "cannot load such file -- #{DecoyGems::NAME}"
      refute_predicate status, :success?
    end
  end

  def test_would_load_that_gem_in_a_child_that_reads_the_gem_variables
    DecoyGems.open do |gems|
      _, error, status = Open3.capture3(ChildRuby::UNBUNDLED.merge(gems.variables), Gem.ruby, "-e", DecoyGems::REQUIRE)

      assert_equal "", error
      assert_predicate status, :success?
    end
  end
end
