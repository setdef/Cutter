# frozen_string_literal: true

require_relative "key_pair"
require_relative "undoing"

module Cutter
  module RecipesAccount
    class Right
      def initialize(keys, secret, title)
        @keys = keys
        @secret = secret
        @title = title
      end

      def grant
        found = @keys.titled(@title)
        renew(found) unless found.any? { !it.fetch("read_only") } && @secret.there?
      end

      private

      def renew(old)
        KeyPair.make(@title) { |public_half, private_half| store(public_half, private_half) }
        # The project had these before, and nobody has their private half now.
        old.each { @keys.delete(it) }
      end

      def store(public_half, private_half)
        # Nobody has the private half of a key that didn't get there.
        added = @keys.add(@title, public_half)
        Undoing.new { @keys.delete(added) }.around { @secret.set(private_half) }
      end
    end
  end
end
