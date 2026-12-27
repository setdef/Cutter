# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class KeptSecret
      def initialize(secret, guard)
        @secret = secret
        @guard = guard
      end

      def there? = @secret.there?

      def set(value)
        # The rules are there before the secret is.
        @guard.admit
        @secret.set(value)
      end
    end
  end
end
