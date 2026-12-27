# frozen_string_literal: true

require_relative "shipment"
require_relative "stock"

module Cutter
  module PyPI
    class Publishing
      def initialize(index, trust, program, step)
        @index = index
        @trust = trust
        @program = program
        @step = step
      end

      def problems(wheels, version)
        faults = wheels.filter_map { it.misfit(version) || @program.check(it) }
        faults.empty? ? stocked(Stock.new(wheels, @index)) : faults
      end

      private

      def stocked(stock)
        conflicts = stock.conflicts
        return conflicts unless conflicts.empty?

        stock.there.each { @step.notice("PyPI has #{it} already, so Cutter published nothing of it") }
        shipped(stock.waiting.group_by(&:project).values)
      end

      def shipped(projects)
        # PyPI makes a project the first time it gives a token for it, so
        # Cutter asks for none until it has something to publish.
        return [] if projects.empty?

        shipment = Shipment.new(@program, @trust.token, @step)
        projects.flat_map { shipment.problems(it) }
      end
    end
  end
end
