# frozen_string_literal: true

require_relative "relayed"

module Cutter
  module CommandLine
    class RubyGemsPlan
      NOTES = [
        "RubyGems.org gives a key only for your password, as gem signin asks for it, and for a second factor if you",
        "have one. cutter asks for them once, sends them to rubygems.org alone, and keeps neither them nor the key.",
        "The key expires in 10 minutes. You can delete it sooner at https://rubygems.org/profile/api_keys."
      ].freeze
      # What comes next, by whether every gem is set up.
      NEXTS = {
        true => ["Cutter publishes every later release to RubyGems.org, and nobody does anything for one."],
        false => ["Put right what stopped a gem, then run cutter connect rubygems again. It does only what is " \
                  "missing."]
      }.freeze

      def initialize(project, tasks, session)
        @project = project
        @tasks = tasks
        @session = session
        @nexts = NEXTS
      end

      # @dynamic project, tasks
      attr_reader :project, :tasks

      def notes = NOTES

      def open = Relayed.refusing { @session.open }

      def close = @session.close

      def nexts(whole) = @nexts.fetch(whole)
    end
  end
end
