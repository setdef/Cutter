# frozen_string_literal: true

require "shellwords"
require "tmpdir"
require "uri"
require_relative "concealed"

module Cutter
  class Credentials
    include Concealed

    # GitHub takes a run's token as the password of any user name; this is
    # the one actions/checkout gives.
    USER = "x-access-token"

    def initialize(token, server_url)
      @token = token
      @server = URI(server_url)
    end

    def with
      # The token goes in a file that only this user can read, which git's
      # own store helper reads, and which is gone once git is done: never in
      # git's command line, its environment, or the checkout's config.
      Dir.mktmpdir do |folder|
        path = File.join(folder, "credentials")
        # Binary, since git's store helper reads a CR of Windows' line ending
        # as part of the host's name.
        File.open(path, "wb", 0o600) { it.write("#{line}\n") }
        yield ["-c", "credential.helper=", "-c", "credential.helper=store --file=#{Shellwords.escape(path)}"]
      end
    end

    private

    def line = "#{@server.scheme}://#{USER}:#{URI.encode_uri_component(@token)}@#{host}"

    def host = [@server.host, port].compact.join(":")

    def port = @server.port.then { it unless it == @server.default_port }
  end
end
