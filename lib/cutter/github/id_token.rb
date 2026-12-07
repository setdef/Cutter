# frozen_string_literal: true

require "net/http"
require "uri"
require_relative "../concealed"
require_relative "error"
require_relative "exchange"

module Cutter
  module GitHub
    class IdToken
      include Concealed

      MISSING = "GitHub gave this job no ID token: grant id-token: write to the job that calls the rubygems workflow"
      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze

      def initialize(url, request_token, log, timeouts: TIMEOUTS)
        @url = url
        @request_token = request_token
        @log = log
        @timeouts = timeouts
      end

      def for(audience)
        raise Error, MISSING if @url.empty? || @request_token.empty?

        # GitHub's runner gives the job a URL with a query already, so the
        # audience goes after it.
        link = URI("#{@url}&audience=#{URI.encode_www_form_component(audience)}")
        request = Net::HTTP::Get.new(link, "Authorization" => "Bearer #{@request_token}", "User-Agent" => "Cutter")
        Exchange.new(request, @timeouts, @log).response.json.fetch("value")
      end
    end
  end
end
