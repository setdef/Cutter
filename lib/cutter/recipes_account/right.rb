# frozen_string_literal: true

require_relative "key_pair"
require_relative "undoing"

module Cutter
  module RecipesAccount
    class Right
      def initialize(keyring, secret, title)
        @keyring = keyring
        @secret = secret
        @title = title
      end

      def grant
        renew(@keyring.outdated) unless @keyring.writable? && @secret.there?
        @keyring.spared
      end

      private

      def renew(old)
        KeyPair.make(@title) { |public_half, private_half| store(public_half, private_half) }
        # The project had these before, and nobody has their private half now.
        old.each { @keyring.delete(it) }
      end

      def store(public_half, private_half)
        # Nobody has the private half of a key that didn't get there.
        added = @keyring.add(public_half)
        Undoing.new { @keyring.delete(added) }.around { @secret.set(private_half) }
      end
    end
  end
end
