# frozen_string_literal: true

require_relative "../rubygems/api"
require_relative "../rubygems/catalog"
require_relative "rubygems_login"
require_relative "rubygems_session"

module Cutter
  module CommandLine
    class RubyGemsSite
      def initialize(url, console)
        api = RubyGems::Api.new(url, console.err)
        @catalog = RubyGems::Catalog.new(api)
        @session = RubyGemsSession.new(RubyGemsLogin.new(console, api))
      end

      # @dynamic catalog, session
      attr_reader :catalog, :session
    end
  end
end
