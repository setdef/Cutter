# frozen_string_literal: true

require "open3"
require_relative "../command_line/refusal"
require_relative "batch_file"
require_relative "reply"

module Cutter
  module NpmAccount
    class Shell
      # npm waits this many milliseconds for an answer.
      LIMIT = { "NPM_CONFIG_FETCH_TIMEOUT" => "60000", "NPM_CONFIG_FETCH_RETRIES" => "1" }.freeze
      MISSING = "found no npm; cutter connect npm needs npm 11.15.0 or later, which comes with Node.js"

      def initialize(url, home, log, windows: Gem.win_platform?)
        @url = url
        @home = home
        @log = log
        @windows = windows
      end

      # @dynamic url, home
      attr_reader :url, :home

      def version
        out, = Open3.capture3(variables, "npm", "--version", chdir: @home.folder)
        out.strip
      rescue Errno::ENOENT
        raise CommandLine::Refusal, MISSING
      end

      def run(words)
        command = line(words)
        out, err, status = Open3.capture3(variables, *command, "--json", chdir: @home.folder)
        Reply.new(out, err, status.success? == true)
      end

      def log_in
        @home.keep_login
        # npm shows its link, and waits, on the person's terminal. What it
        # says is no part of cutter's answer.
        system(variables, *line(%w[login]), chdir: @home.folder, out: :err)
      end

      private

      def variables = { **@home.variables, **LIMIT }

      def line(words)
        BatchFile.check(words) if @windows
        say(words)
        ["npm", *words, "--registry", @url]
      end

      def say(words)
        # Only the end of the path to a package says anything to a person.
        shown = words.map { File.absolute_path?(it) ? File.basename(it) : it }
        @log.puts "Cutter: npm #{shown.join(' ')}, to #{@url}"
      end
    end
  end
end
