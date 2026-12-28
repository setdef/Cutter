# frozen_string_literal: true

require_relative "command"
require_relative "connect_run"
require_relative "guide"
require_relative "takes"

module Cutter
  module CommandLine
    class Connect < Command
      ABOUT = <<~TEXT
        cutter connect sets up CHANNEL, a package registry or a package
        manager, to take this project's releases from its CI workflow, so that
        no version needs a person. It is the one command of cutter that uses
        the network.

        It shows first what it will do, and for which packages. It asks for no
        other consent than the one CHANNEL asks for, such as a second factor.
        Homebrew and Scoop ask for none, so the command asks for your yes
        itself. For WinGet, it asks for a token of the GitHub account that
        proposes.
        Run it again after you add a package: it does only what is missing.
        With --dry-run, it shows what it would do, and does nothing.

        It keeps no login or key after its end, also when you stop it. It exits
        with 1 when it couldn't set up a package.

        CHANNEL is homebrew, npm, pypi for PyPI, rubygems for RubyGems.org,
        scoop, or winget.
      TEXT

      EXAMPLES = {
        "cutter connect homebrew --dry-run" => "Show what it would make for Homebrew, and make nothing",
        "cutter connect homebrew" => "Set up your tap, its key, and your first formula",
        "cutter connect npm --dry-run" => "Show what it would do on npm, and do nothing",
        "cutter connect npm" => "Set up the packages of your project",
        "cutter connect pypi" => "Show where to set up your projects on PyPI",
        "cutter connect rubygems --dry-run" => "Show what it would do on RubyGems.org, and do nothing",
        "cutter connect rubygems" => "Set up the gems of your newest releases",
        "cutter connect rubygems invoice" => "Set up the gem invoice alone",
        "cutter connect scoop --dry-run" => "Show what it would make for Scoop, and make nothing",
        "cutter connect scoop" => "Set up your bucket, its key, and your first manifest",
        "cutter connect winget" => "Keep a token for WinGet, and make the fork it uses"
      }.freeze

      def initialize(channels)
        super("connect CHANNEL [PACKAGE...]",
              Guide.new("Set up a package registry or package manager to take your releases", ABOUT, EXAMPLES),
              ConnectRun.for(channels), Takes.new(%i[dry_run], %w[text json]))
      end
    end
  end
end
