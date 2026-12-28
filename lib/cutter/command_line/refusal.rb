# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class Refusal < StandardError
      def self.unreadable(name, error) = new("can't read #{Printable.name(name)}: #{error.class.new.message}")

      def self.unwritable(name, error) = new("can't write #{Printable.name(name)}: #{error.class.new.message}")

      def self.replaced(name, problem)
        new("can't write #{Printable.name(name)} over a file Cutter can't use: #{problem}; " \
            "fix the file, or delete it, then run cutter init again")
      end

      def status = 2

      def tell(err, prefix)
        err.puts("#{prefix} #{message}")
        status
      end
    end

    class Unwritten < Refusal
      def status = 1
    end
  end
end
