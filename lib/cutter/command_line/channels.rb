# frozen_string_literal: true

require_relative "channel_work"
require_relative "connect_project"
require_relative "../prose"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Channels
      def initialize(channels)
        @channels = channels
      end

      def work(words, options, console)
        name, *packages = words
        raise UsageError, "connect needs a channel after it: #{Prose.list(names)}" unless name

        ChannelWork.new(name, named(name).plan(packages, ConnectProject.new(options, console)))
      end

      private

      def names = @channels.keys

      def named(name) = @channels.fetch(name) { raise UsageError.unknown(name, "channel", names) }
    end
  end
end
