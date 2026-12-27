# frozen_string_literal: true

module Cutter
  module Npm
    class Stock
      def initialize(packages, registry)
        @found = packages.to_h { [it, it.found(registry)] }
      end

      def waiting = @found.reject { |_, listed| listed.there? }.keys

      def there = @found.select { |package, listed| listed.holds?(package) }.keys

      def conflicts
        # npm never takes a version twice, so another file under it stays.
        (@found.keys - waiting - there).map { "npm has another file as #{it}, and takes a version only once" }
      end
    end
  end
end
