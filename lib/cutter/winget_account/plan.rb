# frozen_string_literal: true

module Cutter
  module WinGetAccount
    class Plan
      FIRST = <<~TEXT.chomp
        Next, commit .config/cutter.yml and the job, and push them. Your next release opens the first request in
        microsoft/winget-pkgs. So does the winget job of your last release, when it has one and you run it again.
        Microsoft's bot then asks %<account>s there to agree to its Contributor License Agreement. Read it, and answer as that
        account. That is once for all your projects, and Cutter never agrees for you.
      TEXT
      # What comes next, by whether everything is set up.
      NEXTS = { true => FIRST, false => "Put right what stopped it, then run this again. It does only what is " \
                                        "missing." }.freeze

      def initialize(setup, tasks, person, given)
        @setup = setup
        @tasks = tasks
        @person = person
        @given = given
      end

      # @dynamic tasks
      attr_reader :tasks

      def project = @setup.to_s

      def notes = @setup.notes

      def open = @person.agree(@setup, @given)

      def close = @given.forget

      def nexts(whole) = [format(NEXTS.fetch(whole), account: @setup.account)]
    end
  end
end
