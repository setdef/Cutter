# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/written_settings"
require "cutter/settings_text"
require "cutter/settings_yaml"

class WrittenSettingsTest < Minitest::Test
  # Strings that YAML reads otherwise when they aren't quoted, or that its
  # quotes have to escape.
  STRINGS = ["", "yes", "no", "on", "~", "null", "true", "1:30", "0o17", "1e3", "2026-12-03", ".inf", "Invoice",
             "a: b", "# not a comment", "- item", "[1]", "{a: 1}", "*alias", "&anchor", "!tag", "%YAML", "@x", "`x",
             " padded ", "\"quoted\"", "'single'", "back\\slash", "a\nb", "a\r\nb", "tab\there", "\u0000\u0007\b\e",
             "del\u007f", "nel\u0085", "c1\u0080\u009f", "ls\u2028ps\u2029", "\ufeffbom", "nonchar\ufffe\uffff",
             "ferró", "日本語", "emoji 🎉", "/slash/", "<<", "sed -i \"s/VERSION = \\\".*\\\"/x/\" lib/v.rb"].freeze

  SETTINGS = [
    {},
    { "changelog" => "docs/CHANGELOG.md" },
    { "changelog" => "my docs/CHANGELOG.md" },
    { "packages" => [{ "prefix" => "invoice/", "changelog" => "gems/invoice/CHANGELOG.md" },
                     { "prefix" => "@acme/receipt@", "changelog" => "CHANGELOG.md" }] },
    { "record-command" => "bundle exec rake version\nbundle install\n", "release-without-tag" => false },
    { "title" => "Invoice", "build-cop" => { "branches" => ["trunk", "release/*"], "per-push-workflow" => "p.yml",
                                             "days" => 0.5 } },
    { "build-cop" => { "branches" => [], "days" => 400 } },
    { "build-cop" => { "days" => 100.0 } },
    { "build-cop" => {} },
    { "build-cop" => { "days" => 1.0e-05 } },
    *STRINGS.map { { "title" => it } },
    *STRINGS.map { { "record-command" => it, "build-cop" => { "per-push-workflow" => it } } }
  ].freeze

  def initialize(name)
    super
    # The same random strings on every run.
    @random = Random.new(88)
  end

  def test_writes_text_that_reads_back_to_the_settings_it_meant
    SETTINGS.each { assert_reads_back(it) }
  end

  def test_writes_random_strings_that_read_back
    200.times { assert_reads_back({ "title" => random_text }) }
  end

  def test_starts_with_the_line_it_is_given
    assert_equal "# yaml-language-server: $schema=x\n{}\n",
                 Cutter::CommandLine::WrittenSettings.new({}, "# yaml-language-server: $schema=x").text
  end

  def test_writes_no_first_line_without_one
    assert_equal "{}\n", Cutter::CommandLine::WrittenSettings.new({}, nil).text
  end

  private

  def assert_reads_back(values)
    text = Cutter::CommandLine::WrittenSettings.new(values, nil).text
    shown = text.dump

    assert_equal values, Cutter::SettingsYaml.new(text).tap(&:problem).document, shown
    assert_kind_of Cutter::FileSettings, Cutter::SettingsText.new(text).settings, shown
  end

  def random_text
    # Any character Ruby holds in a UTF-8 string: every code point but the
    # surrogates.
    Array.new(@random.rand(1..12)) { @random.rand(0..0x10FFFF) }.grep_v(0xD800..0xDFFF).pack("U*")
  end
end
