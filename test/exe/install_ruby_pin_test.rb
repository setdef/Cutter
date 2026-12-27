# frozen_string_literal: true

require "test_helper"
require "support/ruby_install"
require "support/ruby_pin"

class InstallRubyPinTest < Minitest::Test
  PIN = RubyPin.new("https://example.com/ruby.tar.gz", RubyArchive::DIGEST)
  UNUSABLE = [PIN.with(url: "http://example.com/ruby.tar.gz"), PIN.with(digest: "0" * 63), ""].freeze
  MISE = File.read(File.expand_path("../../mise.toml", __dir__)).freeze
  # A release from 1.0.0 on, since before it a breaking change to the rubies
  # didn't raise the major version.
  OUTFIT = %r{\Ahttps://github\.com/outfit-rb/builds/releases/download/v[1-9]\d*\.\d+\.\d+/ruby-[\d.]+\.x86_64_linux\.
              tar\.gz\z}x

  def test_downloads_nothing_without_an_https_url_and_a_whole_digest
    outcomes = UNUSABLE.map { RubyInstall.of(it) }.map { [it.status, it.request.none?] }

    assert_equal [[1, true]] * UNUSABLE.size, outcomes
  end

  def test_says_that_the_pin_is_missing
    assert_includes RubyInstall.of("").output,
                    "::error::mise.toml has no URL and SHA-256 of a Ruby under platforms.linux-x64"
  end

  def test_reads_cutters_pin_of_outfits_default_linux_ruby
    assert_match OUTFIT, RubyInstall.of(MISE).request.url
  end

  def test_reads_the_pin_for_windows_on_a_windows_runner
    assert_match(%r{/ruby-[\d.]+\.x86_64_windows\.tar\.gz\z}, RubyInstall.of(MISE, RUNNER_OS: "Windows").request.url)
  end
end
