# frozen_string_literal: true

module Cutter
  module GitHub
    class Origin
      def initialize(uri)
        @scheme = uri.scheme
        @host = uri.host
        @port = uri.port
      end

      def ==(other) = to_s == other.to_s

      def to_s = "#{@scheme}://#{@host}:#{@port}"
    end
  end
end
