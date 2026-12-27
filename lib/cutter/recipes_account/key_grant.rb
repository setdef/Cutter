# frozen_string_literal: true

require_relative "deploy_keys"
require_relative "keyring"
require_relative "right"
require_relative "task"
require_relative "titles"

module Cutter
  module RecipesAccount
    class KeyGrant
      def initialize(hub, setup, rival)
        @gh = hub
        @setup = setup
        @rival = rival
      end

      def task(secret)
        repository = @setup.repository
        todo = "make a deploy key that may write to #{repository}, and keep it as this secret, unless both are there"
        Task.new(@setup.secret, todo, "it holds a key that may write to #{repository}") do |said|
          said.concat(granted(secret).map { kept(it.fetch("title")) })
        end
      end

      private

      def granted(secret)
        titles = Titles.new(@setup.project, @setup.channel.to_s, @rival.kind.to_s)
        keyring = Keyring.new(DeployKeys.new(@gh, @setup.repository), titles, -> { @rival.shares? })
        Right.new(keyring, secret, titles.own).grant
      end

      def kept(title)
        other = @rival.kind
        "the older key #{title.inspect} stays, since #{other} may push with it: cutter connect #{other.job} " \
          "replaces it, or delete it at https://github.com/#{@setup.repository}/settings/keys if #{other} doesn't"
      end
    end
  end
end
