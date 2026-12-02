# frozen_string_literal: true

require_relative "../credentials"

module Cutter
  module GitHub
    class AppCredentials
      def initialize(installation, server_url)
        @installation = installation
        @server_url = server_url
      end

      def with(&)
        # The token is minted when git first needs it, so a run that pushes
        # no workflow change never asks GitHub for one.
        token = @token ||= @installation.mint
        Credentials.new(token, @server_url).with(&)
      end
    end
  end
end
