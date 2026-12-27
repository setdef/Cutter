# frozen_string_literal: true

require "json"
require_relative "../unpublishable"

module Cutter
  module Scoop
    class ValidatorOutput
      # An error of Scoop's: what it says, and the line of the manifest.
      ERROR = /Error: (?<said>.*)\n\s*\[\^\] Line: .*:(?<line>\d+):\d+/
      # What it says of a file that it can't read as JSON.
      UNREAD = /\A\s*\[\*\] (?<said>.*)/
      NOTHING = "Scoop's check failed, and gave no reason that Cutter can read"

      def self.errors(out)
        found = JSON.parse(out)
        found if found.is_a?(Array) && found.all?(String)
      rescue JSON::ParserError
        nil
      end

      def self.fault(error)
        # Without the path of the manifest, which is another on each run, and
        # without the column, which a longer version moves.
        found = ERROR.match(error)
        return "#{found[:said].to_s.delete_suffix('.')}, on line #{found[:line]}" if found

        UNREAD.match(error)&.[](:said) || error
      end

      def initialize(out, passed)
        @out = out
        @passed = passed
      end

      def faults
        said = ValidatorOutput.errors(@out) if @passed
        # A check that didn't run finds nothing wrong in any manifest, and must
        # pass none.
        said or raise Unpublishable, NOTHING
        said.map { ValidatorOutput.fault(it) }.uniq
      end
    end
  end
end
