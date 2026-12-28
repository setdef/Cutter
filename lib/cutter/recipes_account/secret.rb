# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Secret
      def self.of(hub, setup)
        new(hub, setup.secret, ["--repo", setup.project, "--env", setup.environment])
      end

      def initialize(hub, name, place)
        @gh = hub
        @name = name
        @place = place
      end

      def there?
        # GitHub has every secret's name in capitals.
        names = @gh.run(["secret", "list", *@place, "--json", "name"]).json
        names.any? { it["name"] == @name.upcase }
      end

      def set(value) = @gh.run(["secret", "set", @name, *@place], value).check
    end
  end
end
