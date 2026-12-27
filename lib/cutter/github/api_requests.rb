# frozen_string_literal: true

require "net/http"
require "uri"
require_relative "../concealed"
require_relative "error"
require_relative "origin"

module Cutter
  module GitHub
    class ApiRequests
      include Concealed

      def initialize(api_url, token)
        @base = URI("#{api_url.chomp('/')}/")
        @token = token
      end

      def make(kind, target, headers = {}) = kind.new(uri(target), self.headers.merge(headers))

      def own(link)
        target = uri(link)
        named = Origin.new(target)
        own = Origin.new(@base)
        raise Error, refusal(named, own) unless named == own

        target.to_s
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
        { "Accept" => "application/vnd.github+json", "X-GitHub-Api-Version" => "2022-11-28",
          "User-Agent" => "Cutter", **authorization }
      end

      def authorization
        # GitHub refuses an empty token, and answers a request that has none
        # for what anyone may read.
        @token.empty? ? {} : { "Authorization" => "Bearer #{@token}" }
      end
    end
  end
end
