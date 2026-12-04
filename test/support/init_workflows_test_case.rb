# frozen_string_literal: true

require "support/init_test_case"

class InitWorkflowsTestCase < InitTestCase
  # The commit of Cutter the project's workflows pin.
  CALLED = "89abcdef0123456789abcdef0123456789abcdef"
  CALLED_SCHEMA = SCHEMA.sub(PIN, CALLED)

  RELEASE = <<~YAML.freeze
    name: CI
    on:
      push:
        branches: [trunk]
    jobs:
      version:
        uses: setdef/Cutter/.github/workflows/version.yml@#{CALLED} # v0.8.3
        with:
          changelog: docs/CHANGELOG.md
      release:
        needs: [version]
        if: ${{ !cancelled() }}
        uses: setdef/Cutter/.github/workflows/release.yml@#{CALLED} # v0.8.3
        with:
          artifact: release
          title: Invoice
          changelog: docs/CHANGELOG.md
          record-command: |
            sed -i x lib/v.rb
  YAML

  BUILD_COP = <<~YAML.freeze
    on:
      schedule:
        - cron: "11 * * * *"
    jobs:
      build-cop:
        uses: setdef/Cutter/.github/workflows/build-cop.yml@#{CALLED} # v0.8.3
        with:
          revert: true
          branches: trunk main
          days: 0.5
  YAML

  private

  def workflow(name, text) = add(".github/workflows/#{name}" => text)
end
