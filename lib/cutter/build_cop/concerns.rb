# frozen_string_literal: true

require_relative "../issues/concern"
require_relative "../issues/literal"
require_relative "../release_concerns"

module Cutter
  module BuildCop
    module Concerns
      # The key of the problem that stops every run of the build cop until
      # the caller's setup changes, and the title of its issue, whatever
      # stops the run: a later run edits an issue's body and never its title.
      SETUP = "build-cop setup"
      TITLE = "The build cop can't run"
      REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/build-cop.md"
      GUIDE = "[What to do when trunk is red](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/build-cop.md)"

      def self.key(branch) = "build-cop #{branch}"

      def self.branch(name, lines)
        shown = Issues::Literal.new(name).span
        Issues::Concern.new(
          key: key(name), title: "The build cop can't put #{shown} right", happened: lines,
          tried: "The build cop runs failed jobs again, and then looks for the commit that broke #{shown}, to revert " \
                 "it, as [What a run does](#{REFERENCE}#what-a-run-does) says. What happened says where it stopped.",
          todo: "Fix or revert what the lines under What happened name, and push. #{GUIDE} goes through the usual " \
                "cases. The build cop closes this issue once #{shown} is green."
        )
      end

      def self.refused(message)
        Issues::Concern.new(
          key: SETUP, title: TITLE, happened: [message],
          tried: "The build cop asked GitHub for what every run of it needs, and GitHub refused.",
          todo: "Put right what the answer names. The job that calls the build cop needs its [permissions]" \
                "(#{REFERENCE}#permissions), your workflow needs `workflow_dispatch`, and a [GitHub App]" \
                "(#{ReleaseConcerns::REFERENCE}/github-app.md) has to be installed on the repository. The next run " \
                "that gets past it closes this issue."
        )
      end

      def self.stopped(message)
        Issues::Concern.new(
          key: SETUP, title: TITLE, happened: [message],
          tried: "The build cop read its inputs and your settings, and can't use what What happened names.",
          todo: "Put it right: in `.config/cutter.yml`, as [Settings](#{ReleaseConcerns::REFERENCE}/settings.md) " \
                "says, or among the build cop's [inputs](#{REFERENCE}#inputs). The next run that gets past it closes " \
                "this issue."
        )
      end
    end
  end
end
