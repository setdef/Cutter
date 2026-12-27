# frozen_string_literal: true

module Cutter
  module CommandLine
    class CutterWorkflow
      def initialize(file)
        @file = file
        # GitHub reads an owner's and a repository's name in any case.
        @uses = %r{\A(?i:setdef/cutter)/\.github/workflows/#{Regexp.escape(file)}@\S+\z}
      end

      def to_s = @file

      def in?(job) = @uses.match?(job["uses"].to_s)

      def environment_keys = [%w[with environment]]
    end
  end
end
