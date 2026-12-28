# frozen_string_literal: true

module Cutter
  module WinGetAccount
    # What to set up: the project's repository and the workflow with the job,
    # the environment that keeps the secret, the secret's name, and the account
    # that proposes.
    Setup = Data.define(:project, :workflow, :environment, :secret, :account, :heard)

    class Setup
      # @dynamic project, workflow, environment, secret, account, heard

      NEEDED = <<~TEXT.chomp
        Before you start, have a GitHub account %<account>s that can't write to %<project>s. Only a person can make one,
        at https://github.com/signup, and one does for all your projects. Only a person can agree to Microsoft's
        Contributor License Agreement as that account, which Microsoft's bot asks for on the first request, once for all
        your projects. cutter never agrees for you.
      TEXT
      REACH = <<~TEXT.chomp
        cutter asks you for a token of it. That can write to every public repository that %<account>s can write to. It
        doesn't end, but GitHub removes one that nobody used for a year. To take it back, delete it at
        https://github.com/settings/tokens, signed in as %<account>s.
      TEXT
      UNHEARD = <<~TEXT.chomp
        No workflow here calls Cutter's build cop with revert: true, so nothing tells you what Microsoft answers. The
        job's summary links each request: look there.
      TEXT

      def to_s = "#{project} and its workflow #{workflow}"

      def notes = [format(NEEDED, account:, project:), format(REACH, account:), (UNHEARD unless heard)].compact
    end
  end
end
