# frozen_string_literal: true

require_relative "../command_line/closing"

module Cutter
  module PyPIAccount
    class Plan
      UNSEEN = <<~TEXT.chomp
        PyPI takes a publisher on its website alone, and tells nobody whether one is there. So cutter waits for you
        at each project, sees no password and no token, and takes your word. Your next release shows whether it's
        right.
      TEXT
      CLOSING = CommandLine::Closing.new(
        ["Next, release a version. PyPI makes a new project only then, and keeps its name for nobody until",
         "it does. If something is missing, the job files an issue that says what."],
        ["Do what is left, then run cutter connect pypi again."]
      )

      def initialize(publisher, tasks, person, gate)
        @publisher = publisher
        @tasks = tasks
        @person = person
        @gate = gate
      end

      # @dynamic tasks
      attr_reader :tasks

      def project = @publisher.to_s

      def notes = [UNSEEN, *@publisher.warnings]

      def open
        @person.check
        @gate.open
      end

      def close
        # The command never had a login or a key.
      end

      def closing = CLOSING
    end
  end
end
