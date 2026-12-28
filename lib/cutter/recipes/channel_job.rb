# frozen_string_literal: true

require_relative "remote"
require_relative "request"
require_relative "supply"

module Cutter
  module Recipes
    class ChannelJob
      def initialize(channel, env, input, streams)
        out, log = streams
        @channel = channel
        @remote = Remote.new(env, input, log)
        @request = Request.new(env, channel, out)
      end

      private

      # @dynamic channel, remote, request
      attr_reader :channel, :remote, :request

      def supply(releases, place)
        published = remote.releases
        request.preview(releases, place, published)
        Supply.new(published, place)
      end
    end
  end
end
