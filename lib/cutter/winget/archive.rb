# frozen_string_literal: true

require_relative "unready"

module Cutter
  module WinGet
    class Archive
      def self.sole(programs) = (programs.first if programs.one?)

      def initialize(name, paths)
        @name = name
        @programs = paths.grep(/\.exe\z/i)
      end

      def program = Archive.sole(named) || Archive.sole(@programs) || raise(Unready, unclear)

      private

      def named
        # An app's archive may hold more programs than the app, such as the
        # Ruby that it runs on.
        @programs.select { @name.downcase.start_with?(File.basename(it, ".*").downcase) }
      end

      def unclear
        "Cutter can't tell which program in #{@name} is the app: " \
          "#{@programs.empty? ? 'it has none' : @programs.join(', ')}"
      end
    end
  end
end
