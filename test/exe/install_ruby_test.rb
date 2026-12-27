# frozen_string_literal: true

require "test_helper"
require "support/ruby_install"
require "support/ruby_pin"

class InstallRubyTest < Minitest::Test
  URL = "https://example.com/v1.2.3/ruby-4.1.0.x86_64_linux.tar.gz"
  PIN = RubyPin.new(URL, RubyArchive::DIGEST)
  OTHER = ("0" * 64).freeze

  def test_puts_the_pinned_ruby_first_on_the_path_of_the_steps_after_it
    assert_equal [0, "ROOT/temp/cutter-ruby/bin\n", true], RubyInstall.of(PIN).outcome
  end

  def test_says_what_it_downloads_and_which_ruby_it_installed
    assert_equal "Downloading #{URL}\nruby 4.1.0\n", RubyInstall.of(PIN).output
  end

  def test_takes_a_program_at_the_top_of_its_archive
    archive = RubyArchive.holding("ruby-x86_64_linux/ruby")

    assert_equal [0, "ROOT/temp/cutter-ruby\n", true],
                 RubyInstall.of(PIN.with(digest: Digest::SHA256.hexdigest(archive)), archive).outcome
  end

  def test_neither_unpacks_nor_runs_an_archive_with_another_digest
    assert_equal [1, "", false], RubyInstall.of(PIN.with(digest: OTHER)).outcome
  end

  def test_says_which_digest_the_archive_has_when_it_is_another
    assert_includes RubyInstall.of(PIN.with(digest: OTHER)).output,
                    "::error::The SHA-256 of #{URL} is #{RubyArchive::DIGEST}, not #{OTHER}"
  end

  def test_asks_for_the_archive_over_https_alone_and_within_a_time_limit
    assert_equal ["=https", "120"], RubyInstall.of(PIN).request.options("--proto", "--max-time")
  end
end
