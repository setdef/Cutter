# frozen_string_literal: true

require_relative "closing"
require_relative "relayed"

module Cutter
  module CommandLine
    class RubyGemsPlan
      NOTES = [
        "RubyGems.org gives a key only for your password, as gem signin asks for it, and for a second factor if you",
        "have one. cutter asks for them once, sends them to rubygems.org alone, and keeps neither them nor the key.",
        "The key expires in 10 minutes. You can delete it sooner at https://rubygems.org/profile/api_keys."
      ].freeze
      CLOSING = Closing.new(
        ["Cutter publishes every later release to RubyGems.org, and nobody does anything for one."],
        ["Put right what stopped a gem, then run cutter connect rubygems again. It does only what is missing."]
      )

      def initialize(project, tasks, session, gate)
        @project = project
        @tasks = tasks
        @session = session
        @gate = gate
      end

      # @dynamic project, tasks
      attr_reader :project, :tasks

      def notes = NOTES

      def open
        # The login that asks nothing comes first.
        @gate.open
        Relayed.refusing { @session.open }
      end

      def close = @session.close

      def closing = CLOSING
    end
  end
end
