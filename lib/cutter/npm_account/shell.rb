# frozen_string_literal: true

require "open3"
require_relative "../command_line/refusal"
require_relative "batch_file"
require_relative "command"
require_relative "reply"

module Cutter
  module NpmAccount
    class Shell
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
        out, = Open3.capture3(@home.variables, "npm", "--version", chdir: @home.folder)
        out.strip
      rescue Errno::ENOENT
        raise CommandLine::Refusal, MISSING
      end

      def run(words)
        command = Command.new(words)
        line = line(command)
        out, err, status = Open3.capture3(variables(command), *line, "--json", chdir: @home.folder)
        Reply.new(out, err, status.success? == true)
      end

      def log_in
        @home.keep_login
        command = Command.new(%w[login])
        # npm shows its link, and waits, on the person's terminal. What it
        # says is no part of cutter's answer.
        system(variables(command), *line(command), chdir: @home.folder, out: :err)
      end

      private

      def variables(command) = { **@home.variables, **command.limit }

      def line(command)
        words = command.to_a
        BatchFile.check(words) if @windows
        @log.puts "Cutter: npm #{command}, to #{@url}"
        ["npm", *words, "--registry", @url]
      end
    end
  end
end
