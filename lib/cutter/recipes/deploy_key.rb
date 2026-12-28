# frozen_string_literal: true

require "shellwords"
require "tmpdir"
require_relative "../concealed"
require_relative "../unpublishable"

module Cutter
  module Recipes
    class DeployKey
      include Concealed

      # ssh reads no settings of the computer's, trusts GitHub's keys alone,
      # asks nobody anything, and gives up on a server that doesn't answer.
      SETTINGS = { "IdentitiesOnly" => "yes", "BatchMode" => "yes", "StrictHostKeyChecking" => "yes",
                   "ConnectTimeout" => "10", "ServerAliveInterval" => "15", "ServerAliveCountMax" => "4" }.freeze
      # The addresses that git fetches from need no key, and take none.
      SSH = "url.git@github.com:.insteadOf=https://github.com/"

      REFUSED = "git push failed, as it does once the deploy key is gone from the repository; the log has git's words"

      def initialize(key, hosts)
        @key = key.delete("\r").strip
        @hosts = hosts
      end

      def with
        raise Unpublishable, "the secret with the deploy key is empty" if @key.empty?

        # The key goes in a file that only this user can read, which is gone
        # once git is done: never in a command line or an environment.
        Dir.mktmpdir do |folder|
          yield ["-c", "core.sshCommand=#{Shellwords.join(ssh(folder))}", "-c", SSH]
        end
      end

      private

      def ssh(folder)
        settings = SETTINGS.merge("UserKnownHostsFile" => written(folder, "hosts", @hosts.lines))
        ["ssh", "-F", "none", "-i", written(folder, "key", @key),
         *settings.flat_map { |name, value| ["-o", "#{name}=#{value}"] }]
      end

      def written(folder, name, text)
        File.join(folder, name).tap { |path| File.open(path, "wb", 0o600) { it.write("#{text}\n") } }
      end
    end
  end
end
