# frozen_string_literal: true

module Cutter
  module GitHub
    class HostKeys
      def initialize(connection)
        @connection = connection
      end

      def lines
        # GitHub's API gives the keys of its git server, so that ssh trusts
        # no other, and Cutter keeps up with a key that GitHub changes.
        @connection.request("GET", "meta").json.fetch("ssh_keys").map { "github.com #{it}" }.join("\n")
      end
    end
  end
end
