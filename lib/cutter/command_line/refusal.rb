# frozen_string_literal: true

module Cutter
  module CommandLine
    class Refusal < StandardError
      def self.unreadable(name, error) = new("can't read #{name}: #{error.class.new.message}")

      def status = 2

      def tell(err, prefix)
        err.puts("#{prefix} #{message}")
        status
      end
    end
  end
end
