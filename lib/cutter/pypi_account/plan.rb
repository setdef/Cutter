# frozen_string_literal: true

module Cutter
  module PyPIAccount
    class Plan
      UNSEEN = <<~TEXT.chomp
        PyPI takes a publisher on its website alone, and tells nobody whether one is there. So cutter waits for you
        at each project, sees no password and no token, and takes your word. Your next release shows whether it's
        right.
      TEXT
      # What comes next, by whether every project is set up.
      NEXTS = {
        true => ["Next, release a version. PyPI makes a new project only then, and keeps its name for nobody until",
                 "it does. If something is missing, the job files an issue that says what."],
        false => ["Do what is left, then run cutter connect pypi again."]
      }.freeze

      def initialize(publisher, tasks, person)
        @publisher = publisher
        @tasks = tasks
        @person = person
        @nexts = NEXTS
      end

      # @dynamic tasks
      attr_reader :tasks

      def project = @publisher.to_s

      def notes = [UNSEEN, *@publisher.warnings]

      def open = @person.check

      def close
        # The command never had a login or a key.
      end

      def nexts(whole) = @nexts.fetch(whole)
    end
  end
end
