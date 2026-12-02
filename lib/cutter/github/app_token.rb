# frozen_string_literal: true

require_relative "../concealed"
require_relative "../credentials"

module Cutter
  module GitHub
    class AppToken
      include Concealed

      def initialize(app, installation, server_url, step)
        @app = app
        @installation = installation
        @server_url = server_url
        @step = step
      end

      def given? = @app.given?

      def problem = @app.problem

      def minted
        # The token is minted when it is first needed, so a run that changes
        # no workflow file never asks GitHub for one.
        @minted ||= @installation.mint.tap { @step.mask(it) }
      end

      def with(&) = Credentials.new(minted, @server_url).with(&)

      def bisect_branches = @installation.bisect_branches(minted)
    end
  end
end
