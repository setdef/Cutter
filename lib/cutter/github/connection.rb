# frozen_string_literal: true

require "json"
require "net/http"
require_relative "../concealed"
require_relative "api_requests"
require_relative "body"
require_relative "download"
require_relative "exchange"

module Cutter
  module GitHub
    class Connection
      include Concealed

      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze

      def initialize(api_url, token, log, timeouts: TIMEOUTS)
        @requests = ApiRequests.new(api_url, token)
        @token = token
        @log = log
        @timeouts = timeouts
      end

      def problem
        "the release step got no GitHub token on standard input; run the release job again" if @token.empty?
      end

      def request(method, target, body: nil)
        request = @requests.make(Net::HTTP.const_get(method.capitalize), target)
        request.body = JSON.generate(body) if body
        exchange(request)
      end

      def follow(link) = request("GET", @requests.own(link))

      def raw(target) = exchange(get(target, "#{Body::RAW}+json"))

      def upload(target, path)
        File.open(path, "rb") do |file|
          request = @requests.make(Net::HTTP::Post, target, "Content-Type" => "application/octet-stream",
                                                            "Content-Length" => file.size.to_s)
          request.body_stream = file
          exchange(request)
        end
      end

      def download(target) = Download.new(get(target, "application/octet-stream"), @timeouts, @log).bytes

      private

      def get(target, accept) = @requests.make(Net::HTTP::Get, target, "Accept" => accept)

      def exchange(request) = Exchange.new(request, @timeouts, @log).response
    end
  end
end
