# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module WinGetAccount
    module Contract
      SETTINGS = <<~TEXT
        .config/cutter.yml doesn't say which package this is on WinGet. Add this to it, with the package's name and \
        the account that proposes it, and run this again:

          winget:
            package: %<package>s
            account: %<owner>s-bot

        In a repository of several packages, winget has the account alone, and each entry of packages has a winget \
        with its package.
      TEXT
      JOB = <<~TEXT
        %<none>s. This is the job:

          winget:
            needs: release
            if: needs.release.outputs.published == 'true'
            uses: setdef/Cutter/.github/workflows/winget.yml@vX.Y.Z
            permissions:
              contents: read
              issues: write
            with:
              releases: ${{ needs.release.outputs.releases }}
              environment: winget
            secrets:
              account-token: ${{ secrets.WINGET_TOKEN }}

        Give it the version of Cutter that your release job has.
      TEXT

      def self.settings(repository)
        owner, name = repository.split("/", 2)
        package = [owner, name].map { |word| word.to_s.sub(/\A./, &:upcase) }.join(".")
        CommandLine::Refusal.new(format(SETTINGS, package:, owner:).chomp)
      end

      def self.job(missing) = CommandLine::Refusal.new(format(JOB, none: missing.to_s).chomp)
    end
  end
end
