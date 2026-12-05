# frozen_string_literal: true

module Cutter
  module CommandLine
    module Links
      # GitHub Issues are open to the project's collaborators only.
      FORUM = "https://forum.setdef.com/c/cutter"

      # The web version of the command line's documentation, whose section for
      # each command is the command's name after `cutter-`.
      REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/cli.md"

      REPORT = "Ask questions and report problems on the Cutter forum:\n  #{FORUM}\n".freeze
    end
  end
end
