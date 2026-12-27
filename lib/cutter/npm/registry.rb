# frozen_string_literal: true

require "net/http"
require "stringio"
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
        @url = url
        @timeouts = timeouts
        @site = Site.new(url, log, timeouts)
      end

      def unlogged = Registry.new(@url, StringIO.new, timeouts: @timeouts)

      def host = @site.host

      def find(name, version)
        # npm answers for one version, or for a dist-tag, from the registry
        # itself. Its answer for a whole package may be 5 minutes old.
        link = link(name, after: "/#{URI.encode_uri_component(version)}")
        Listed.new(ask(Net::HTTP::Get.new(link, "Accept" => "application/json")).document)
      end

      def publishers(name)
        # The trusted publishers that a version of the package came from. npm's
        # answer may be 5 minutes old without `write=true`, which its CLI gives
        # before it changes a package.
        link = link(name, after: "?write=true")
        package = ask(Net::HTTP::Get.new(link, "Accept" => "application/json")).document
        Hash(package["versions"]).values.filter_map { it.dig("_npmUser", "trustedPublisher", "oidcConfigId") }.uniq
      end

      def setting(name)
        # A person's own settings may send a scope's packages to another
        # registry, such as GitHub's.
        scope = name[%r{\A@[^/]+(?=/)}]
        scope ? ["--#{scope}:registry=#{@url}"] : []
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
