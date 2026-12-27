# frozen_string_literal: true

require_relative "visit"
require_relative "wait"

module Cutter
  module PyPIAccount
    class Visits
      def initialize(index, pages, person)
        @index = index
        @pages = pages
        @person = person
      end

      def of(names)
        missing = names.reject { @index.files(it) }
        names.map { missing.include?(it) ? created(it, missing.fetch(0)) : visit(it, @pages.project(it)) }
      end

      private

      def created(name, first)
        # PyPI takes no second publisher of one workflow and environment for a
        # project that isn't there, until the first has made its project.
        name == first ? visit(name, @pages.account(name)) : Wait.new(name, first)
      end

      def visit(name, page) = Visit.new(name, page, @person)
    end
  end
end
