# frozen_string_literal: true

require_relative "../concealed"

module Cutter
  module CommandLine
    class RubyGemsSession
      include Concealed

      def initialize(login)
        @login = login
        @owner = nil
      end

      def check = @login.check

      def open = @owner = @login.owner

      def close
        # RubyGems.org has no request that deletes a key, so the command
        # forgets it, and it expires.
        @owner = nil
      end

      def push(bytes) = owner.push(bytes)

      def trust(gem, publisher) = owner.trust(gem, publisher)

      private

      def owner = @owner || raise(IOError, "nobody is signed in")
    end
  end
end
