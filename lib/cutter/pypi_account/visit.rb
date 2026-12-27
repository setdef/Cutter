# frozen_string_literal: true

module Cutter
  module PyPIAccount
    class Visit
      def initialize(package, page, person)
        @package = package
        @page = page
        @person = person
      end

      # @dynamic package
      attr_reader :package

      def todo = @page.todo

      def run
        workflow = @page.workflow
        return if @person.did?(["#{package}:", *@page.steps], "#{workflow} for #{package}")

        "you said that PyPI doesn't list #{workflow} for it"
      end

      def done = "set up, as you said"
    end
  end
end
