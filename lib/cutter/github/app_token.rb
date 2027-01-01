# frozen_string_literal: true

require_relative "../concealed"
require_relative "../credentials"
require_relative "../fresh_secret"

module Cutter
  module GitHub
    class AppToken
      include Concealed

      def initialize(app, installation, server_url, step, clock: Time)
        @app = app
        @installation = installation
        @server_url = server_url
        @token = FreshSecret.new(step, clock) { installation.mint }
      end

      def given? = @app.given?

      def problem = @app.problem

      def minted = @token.value

      def with(&) = Credentials.new(minted, @server_url).with(&)

      def connection = @installation.connection(minted)
    end
  end
end
