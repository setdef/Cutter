# frozen_string_literal: true

require "json"
require "net/http"
require_relative "../concealed"
require_relative "api_requests"
require_relative "body"
require_relative "wire"

module Cutter
  module GitHub
    class Connection
      include Concealed

      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze

      def initialize(api_url, token, log, timeouts: TIMEOUTS)
        @requests = ApiRequests.new(api_url, token)
        @token = token
        @wire = Wire.new(timeouts, log)
      end

      def allowance = @wire.allowance

      def patient(waits = Waits.new) = @wire.patient(self, waits)

      def problem
        "the release step got no GitHub token on standard input; run the release job again" if @token.empty?
      end

      def request(method, target, body: nil)
        request = @requests.make(Net::HTTP.const_get(method.capitalize), target)
        request.body = JSON.generate(body) if body
        @wire.response(request)
      end

      def list(target) = request("GET", target).pages(self).flatten

      def follow(link) = request("GET", @requests.own(link))

      def raw(target) = @wire.response(get(target, "#{Body::RAW}+json"))

      def upload(target, path)
        File.open(path, "rb") do |file|
          request = @requests.make(Net::HTTP::Post, target, "Content-Type" => "application/octet-stream",
                                                            "Content-Length" => file.size.to_s)
          request.body_stream = file
          @wire.response(request)
        end
      end

      def download(target) = @wire.bytes(get(target, "application/octet-stream"))

      private

      def get(target, accept) = @requests.make(Net::HTTP::Get, target, "Accept" => accept)
    end
  end
end
