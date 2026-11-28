# frozen_string_literal: true

require "net/http"
require_relative "response"

module Cutter
  module GitHub
    class Exchange
      def initialize(request, timeouts, log)
        @request = request
        @timeouts = timeouts
        @log = log
      end

      def response
        @log.puts "Cutter: #{line}"
        Response.new(line, start { |http| http.request(@request) })
      end

      private

      def line = "#{@request.method} #{@request.uri}"

      def start(&)
        uri = @request.uri
        Net::HTTP.start(uri.hostname.to_s, uri.port, use_ssl: secure?, **@timeouts, &)
      end

      def secure? = @request.uri.scheme == "https"
    end
  end
end
