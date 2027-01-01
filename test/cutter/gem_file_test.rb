# frozen_string_literal: true

require "test_helper"
require "cutter/gem_file"
require "cutter/version"
require "support/rubygems_step_test_case"

class GemFileTest < RubyGemsStepTestCase
  VERSION = "1.2.0"
  BYTES = { "invoice-1.2.0.gem" => "gem bytes" }.freeze

  def test_refuses_bytes_whose_digest_github_gives_otherwise
    file = Cutter::GitHub::ReleaseFile.new("invoice-1.2.0.gem", "invoice-1.2.0.gem", "sha256:00")

    assert_equal "GitHub sent bytes of invoice-1.2.0.gem whose SHA-256 is not the digest it gives for the file",
                 Cutter::GemFile.new(file, VERSION, step).push(FakeReleaseFiles.new({ "v1.2.0" => BYTES }),
                                                               FakeRegistry.new)
  end

  def test_gives_rubygems_refusal_when_the_push_fails
    assert_equal "RubyGems.org answered 500 to POST /api/v1/gems", pushed(Raising.new)
  end

  def test_takes_a_file_named_for_the_version_and_a_platform
    assert_nil pushed(FakeRegistry.new, "invoice-1.2.0-x86_64-linux.gem")
  end

  class Raising
    def reached? = false

    def push(_bytes)
      # As TrustedPublishing raises when RubyGems.org refuses the exchange.
      raise Cutter::RubyGems::Refusal, "RubyGems.org answered 500 to POST /api/v1/gems"
    end
  end

  private

  def pushed(registry, name = "invoice-1.2.0.gem")
    files = FakeReleaseFiles.new({ "v1.2.0" => { name => "gem bytes" } })
    StepEnvironment.open do |env|
      Cutter::GemFile.new(files.of("v1.2.0").first, VERSION, Cutter::Step.new(env, out)).push(files, registry)
    end
  end
end
