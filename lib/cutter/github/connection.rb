# frozen_string_literal: true

require "json"
require "net/http"
require "uri"
require_relative "../concealed"
require_relative "exchange"
require_relative "origin"

module Cutter
  module GitHub
    class Connection
      include Concealed

      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze

      def initialize(api_url, token, log, timeouts: TIMEOUTS)
        @base = URI("#{api_url.chomp('/')}/")
        @token = token
        @log = log
        @timeouts = timeouts
      end

      def problem
        "the release step got no GitHub token on standard input; run the release job again" if @token.empty?
      end

      def request(method, target, body: nil)
        request = Net::HTTP.const_get(method.capitalize).new(uri(target), headers)
        request.body = JSON.generate(body) if body
        exchange(request)
      end

      def follow(link)
        target = uri(link)
        named = Origin.new(target)
        own = Origin.new(@base)
        raise Error, refusal(named, own) unless named == own

        request("GET", target.to_s)
      end

      def raw(target)
        exchange(Net::HTTP::Get.new(uri(target), headers.merge("Accept" => "#{Response::RAW}+json")))
      end

      def upload(target, path)
        File.open(path, "rb") do |file|
          request = Net::HTTP::Post.new(uri(target), headers.merge("Content-Type" => "application/octet-stream",
                                                                   "Content-Length" => file.size.to_s))
          request.body_stream = file
          exchange(request)
        end
      end

      private

      def uri(target)
        # A target is a path under the API's URL, or a whole URL that GitHub
        # gave, such as a release's upload URL or the next page of a list.
        URI.join(@base, target.delete_prefix("/"))
      end

      def refusal(named, own)
        "GitHub's Link header names #{named}, which is not the API's #{own}; Cutter did not send its token there"
      end

      def headers
        { "Authorization" => "Bearer #{@token}", "Accept" => "application/vnd.github+json",
          "X-GitHub-Api-Version" => "2022-11-28", "User-Agent" => "Cutter" }
      end

      def exchange(request) = Exchange.new(request, @timeouts, @log).response
    end
  end
end
