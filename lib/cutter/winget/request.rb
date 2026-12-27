# frozen_string_literal: true

require_relative "../version"

module Cutter
  module WinGet
    class Request
      # @dynamic number, paths
      attr_reader :number, :paths

      def initialize(pull, paths)
        @number = pull.fetch("number")
        @url = pull.fetch("html_url")
        @paths = paths
      end

      def version = paths.filter_map { it[%r{/(\d+\.\d+\.\d+)/[^/]+\z}, 1] }.map { Version.parse(it) }.max

      def to_s = @url
    end
  end
end
