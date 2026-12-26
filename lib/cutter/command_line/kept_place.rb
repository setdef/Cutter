# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class KeptPlace
      def initialize(path, place, package)
        @path = path
        @place = place
        @package = package
      end

      def to_h
        { file: @path, line: @place.line, column: @place.column, version: @place.version, package: @package }
      end

      def to_s
        "#{Printable.name(@path.to_s)}:#{@place.line}:#{@place.column}: #{[@package, @place.version].compact.join(' ')}"
      end
    end
  end
end
