# frozen_string_literal: true

require "test_helper"
require "support/loopback"

class NetworkGuardLocalSocketTest < Minitest::Test
  def test_connects_to_a_unix_socket
    Loopback.unix_server do |path|
      socket = Socket.unix(path)

      assert_equal path, socket.remote_address.unix_path
    ensure
      socket&.close
    end
  end
end
