# frozen_string_literal: true

require "test_helper"
require "support/bare_trunk"

class GitIsolationRemoteTest < Minitest::Test
  def test_refuses_a_remote_over_https
    # The address is loopback, so that a test run without the guard fails on
    # a refused connection and never reaches the internet.
    assert_match(/transport 'https' not allowed/, BareTrunk.git("ls-remote", "https://127.0.0.1:9/acme/invoice.git"))
  end

  def test_refuses_a_remote_over_ssh
    assert_match(/transport 'ssh' not allowed/, BareTrunk.git("ls-remote", "ssh://git@127.0.0.1:9/acme/invoice.git"))
  end

  def test_reaches_a_bare_repository_in_a_folder
    BareTrunk.open("README.md" => "# Invoice\n") do |trunk|
      assert_match(%r{refs/heads/trunk}, BareTrunk.git("ls-remote", trunk.url))
    end
  end
end
