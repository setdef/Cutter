# frozen_string_literal: true

require_relative "../npm/registry"
require_relative "account"
require_relative "confirmation"
require_relative "home"
require_relative "plan"
require_relative "setups"
require_relative "stay"

module Cutter
  module NpmAccount
    class Visit
      def initialize(url, console, npm)
        @url = url
        @console = console
        @home = Home.new
        @shell = npm.new(url, @home, err)
      end

      def plan(chosen, workflow)
        tasks = Setups.new(Npm::Registry.new(@url, err), account).of(chosen.names, workflow)
        Plan.new(workflow.to_s, chosen.note, tasks, Stay.new(@shell, @home, err))
      end

      private

      def err = @console.err

      def account = Account.new(@shell, @home, Confirmation.new(@url, @console))
    end
  end
end
