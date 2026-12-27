# frozen_string_literal: true

require "net/http"
require "stringio"
require_relative "../site"
require_relative "reply"

module Cutter
  module RubyGems
    class Api
      TIMEOUTS = { open_timeout: 10, read_timeout: 120, write_timeout: 120 }.freeze

      def initialize(url, log, timeouts: TIMEOUTS)
        @site = Site.new(url, log, timeouts)
        @url = url
        @timeouts = timeouts
      end

      def unlogged = Api.new(@url, StringIO.new, timeouts: @timeouts)

      def get(path, headers = {}) = reply(Net::HTTP::Get.new(@site.link(path), headers))

      def post(path, body, headers)
        request = Net::HTTP::Post.new(@site.link(path), headers)
        request.body = body
        reply(request)
      end

      private

      def reply(request) = Reply.new(Site.asked(request), @site.answer(request))
    end
  end
end
