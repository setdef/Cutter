# frozen_string_literal: true

module Cutter
  module PyPI
    class Stock
      def initialize(wheels, index)
        files = wheels.map(&:project).uniq.to_h { [it, index.files(it).to_h] }
        # The digest that PyPI has for each wheel's name, or nil.
        @held = wheels.to_h { [it, files.fetch(it.project)[it.name]] }
      end

      def waiting = @held.reject { |_, integrity| integrity }.keys

      def there = @held.select { |wheel, integrity| wheel.integrity == integrity }.keys

      def conflicts
        # PyPI never takes a file name twice, so another file under it stays.
        (@held.keys - waiting - there).map { "PyPI has another file as #{it}, and takes a file name only once" }
      end
    end
  end
end
