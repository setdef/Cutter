# frozen_string_literal: true

require "test_helper"
require "support/scoop_install"

class InstallScoopTest < Minitest::Test
  MISE = File.read(File.expand_path("../../mise.toml", __dir__)).freeze
  PINS = MISE.split("\n[_.scoop-job]\n").fetch(1).split("\n\n").fetch(0).lines.freeze
  URL = %r{url = "https://raw\.githubusercontent\.com/ScoopInstaller/Scoop/(\h{40})/[\w./-]+"}

  def test_puts_the_schema_and_the_validator_where_the_workflow_looks
    assert_equal [0, ["schema.json", "supporting/validator/bin/Newtonsoft.Json.Schema.dll",
                      "supporting/validator/bin/Newtonsoft.Json.dll", "supporting/validator/bin/Scoop.Validator.dll"]],
                 ScoopInstall.of(RubyArchive::DIGEST)
  end

  def test_stops_at_a_file_with_another_digest
    assert_equal [1, []], ScoopInstall.of("0" * 64)
  end

  def test_pins_the_schema_and_each_library
    assert_equal(ScoopInstall::KEYS, PINS.map { it[/\A[\w-]+/] })
  end

  def test_pins_every_file_at_one_commit_of_scoops
    assert_equal 1, PINS.map { it[URL, 1] }.uniq.size
  end
end
