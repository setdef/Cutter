# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module NpmAccount
    module BatchFile
      # On Windows, npm is a batch file. cmd.exe, which runs it, acts on these
      # characters of a word whatever quotes are around the word, so a quote in
      # it could end the word and start another command.
      ACTIVE = /["%^\r\n]/

      def self.check(words)
        word = words.grep(ACTIVE).first or return

        raise CommandLine::Refusal, "can't give npm #{word.inspect} on Windows, which acts on its " \
                                    "#{word[ACTIVE].inspect}; rename it, or run this on another system"
      end
    end
  end
end
