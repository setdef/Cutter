# frozen_string_literal: true

require "test_helper"
require "cutter/github/host_keys"
require "support/client_test_case"

class HostKeysTest < ClientTestCase
  def test_gives_ssh_each_key_of_githubs_server
    stand_in.on("GET /meta", { "ssh_keys" => ["ssh-ed25519 AAAA", "ssh-rsa BBBB"] })

    assert_equal "github.com ssh-ed25519 AAAA\ngithub.com ssh-rsa BBBB", Cutter::GitHub::HostKeys.new(connection).lines
  end
end
