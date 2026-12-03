# frozen_string_literal: true

require_relative "../issues/concern"

module Cutter
  module BuildCop
    module WatchConcerns
      # The key of the problem that stops every watch until the caller's setup
      # changes, and the title of its issue, whatever stops the watch.
      KEY = "build-cop watch"
      TITLE = "The build cop's watch stops every run"

      def self.refused(message)
        Issues::Concern.new(
          key: KEY, title: TITLE, happened: [message],
          tried: "The build cop's watch listed the CI runs that the build cop started, to start the build cop " \
                 "again when one ended, and GitHub refused, as it does every watch until the setup changes.",
          todo: "Put right what the answer names: add `workflow_dispatch:` to the `on:` of the workflow that calls " \
                "the build cop, grant its job `actions: write`, name a CI workflow that exists, or set `watch: " \
                "false`. The watch closes this issue once GitHub starts the build cop's workflow for it."
        )
      end
    end
  end
end
