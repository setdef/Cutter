# frozen_string_literal: true

require_relative "audit_output"

module Cutter
  module Homebrew
    class Audit
      # Each kind of computer that a formula may be for, in Homebrew's words. A
      # formula that has no file for one of them stops the check of the others,
      # so each is checked apart once the check of all finds a fault. macOS 26
      # stands for every macOS.
      COMPUTERS = %w[linux tahoe].product(%w[intel arm]).freeze
      ALL = %w[all all].freeze

      def initialize(brew, tap)
        @brew = brew
        @tap = tap
      end

      def sound?(formula) = faults(formula.name, ALL).empty?

      def faults_apart(formula)
        COMPUTERS.flat_map { |computer| faults(formula.name, computer).map { "#{it}, for #{computer.join(' on ')}" } }
      end

      private

      def faults(name, computer)
        trust
        system, processor = computer
        out, passed = @brew.run("audit", "--formula", "--os=#{system}", "--arch=#{processor}", "#{@tap}/#{name}")
        passed ? [] : AuditOutput.new(out).faults
      end

      def trust
        # Homebrew loads nothing of a tap that nobody has said to trust.
        @trust ||= @brew.run("trust", @tap)
      end
    end
  end
end
