# frozen_string_literal: true

require_relative "yaml_lines"

module Cutter
  module CommandLine
    class CopLines
      # The build cop's workflow, for the workflow whose runs it follows.
      NAME = ".github/workflows/build-cop.yml"
      TEXT = <<~YAML
        name: Build cop

        on:
          workflow_run:
            workflows: [%<title>s]
            types: [completed]
          schedule:
            - cron: "11,41 * * * *"
          workflow_dispatch:

        permissions: {}

        jobs:
          build-cop:
            uses: setdef/Cutter/.github/workflows/build-cop.yml@%<pin>s
            permissions:
              contents: write
              actions: write
              issues: write
            with:
              workflow: %<file>s
      YAML
      # The workflow of a project that has none yet, as Getting started
      # names it.
      TITLE = "Test and release"
      FILE = "release.yml"

      def initialize(pin, workflow)
        @pin = pin
        @title, @file = workflow ? [workflow.title, File.basename(workflow.name)] : [TITLE, FILE]
      end

      def text = format(TEXT, pin: @pin, title: YamlLines.word(@title), file: YamlLines.word(@file))
    end
  end
end
