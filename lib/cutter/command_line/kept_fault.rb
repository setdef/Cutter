# frozen_string_literal: true

require_relative "../unwritable_files"

module Cutter
  module CommandLine
    class KeptFault
      def initialize(stated)
        @stated = stated
      end

      def finding(steps)
        words = fault or return
        declaration = @stated.declaration
        # A file Cutter finds has no declaration to stand at.
        [[words, declaration.sought].compact.join(": "), declaration.steps || steps]
      end

      private

      def fault
        # A run stops at these whatever version it would write.
        version = @stated.version
        return @stated.to_s unless version

        "#{@stated.path} states #{version}, and #{UnwritableFiles::READS}" if @stated.unreadable?
      end
    end
  end
end
