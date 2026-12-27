# frozen_string_literal: true

require "net/http"
require "uri"
require_relative "../site"
require_relative "answer"
require_relative "listed"

module Cutter
  module Npm
    class Registry
      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze
      EXCHANGE = "-/npm/v1/oidc/token/exchange/package/"

      def initialize(url, log, timeouts: TIMEOUTS)
        @site = Site.new(url, log, timeouts)
      end

      def host = @site.host

      def find(name, version)
        # npm answers for one version, or for a dist-tag, from the registry
        # itself. Its answer for a whole package may be 5 minutes old.
        link = link(name, after: "/#{URI.encode_uri_component(version)}")
        Listed.new(ask(Net::HTTP::Get.new(link, "Accept" => "application/json")).document)
      end

      def token(name, id_token)
        found = ask(Net::HTTP::Post.new(link(name, before: EXCHANGE), "Authorization" => "Bearer #{id_token}")).token
        found ? yield(found) : found
      end

      private

      def link(name, before: "", after: "") = @site.link("#{before}#{name.sub('/', '%2f')}#{after}")

      def ask(request) = Answer.new(request, @site.answer(request))
    end
  end
end
