# frozen_string_literal: true

require "fileutils"
require "tmpdir"

module Cutter
  module NpmAccount
    class Home
      def initialize
        @folders = []
        @login = {}
      end

      def folder
        # Dir.mktmpdir makes a folder that only its owner can open.
        @folders << Dir.mktmpdir("cutter-npm") if @folders.empty?
        @folders.fetch(0)
      end

      def remove
        FileUtils.rm_r(@folders)
        @folders.clear
      end

      def variables
        # npm trust refuses each option it doesn't know, so npm gets these
        # from its environment, which holds paths and no secret.
        { "NPM_CONFIG_GLOBALCONFIG" => path("global"), "NPM_CONFIG_CACHE" => path("cache"),
          "NPM_CONFIG_UPDATE_NOTIFIER" => "false", **@login }
      end

      def keep_login = @login["NPM_CONFIG_USERCONFIG"] = path("user")

      def confirm(code) = File.open(path("global"), "w", 0o600) { it.write("otp=#{code}\n") }

      def forget = FileUtils.rm_f(path("global"))

      private

      def path(name) = File.join(folder, name)
    end
  end
end
