# frozen_string_literal: true

require_relative "hunk"

module Cutter
  module BuildCop
    class Blobs
      def initialize(git)
        @git = git
      end

      def hunks(from, to) = Hunk.all(@git.bytes(["diff", "--histogram", "-U0", from, to]))

      def lines(blob) = @git.bytes(["cat-file", "blob", blob]).lines

      def store(lines) = @git.bytes(%w[hash-object -w --stdin], lines.join).strip
    end
  end
end
