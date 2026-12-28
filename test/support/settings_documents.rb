# frozen_string_literal: true

require_relative "backports_documents"
require_relative "branch_names_documents"
require_relative "breaking_documents"
require_relative "plain_value_documents"
require_relative "version_files_documents"
require_relative "winget_documents"

module SettingsDocuments
  # Settings files that Cutter's check and the published JSON Schema both
  # judge, each as YAML text, with whether a project can use it. Every file
  # here is YAML that Psych's `safe_load` reads, and the two judge the value
  # it gives.
  #
  # The files of the keys that have a list of their own.
  OTHERS = [BackportsDocuments, BranchNamesDocuments, BreakingDocuments, PlainValueDocuments,
            VersionFilesDocuments, WinGetDocuments].freeze
  # Tag prefixes the packages input refuses.
  BAD_PREFIXES = ["ferro?url/", "ferró/", "../", "a//b/", "/a/", ".a/", "-/", "_/", "@/", "--/", "-/_/", "@-", "a/\n",
                  ""].freeze

  USABLE = [
    "{}\n",
    "changelog: docs/CHANGELOG.md\n",
    "changelog: my docs/CHANGELOG.md\n",
    "changelog: .github/CHANGELOG.md\n",
    "changelog: \"a\\nb.md\"\n",
    "packages: []\n",
    "packages:\n  - prefix: invoice/\n    changelog: gems/invoice/CHANGELOG.md\n  " \
    "- prefix: receipt/\n    changelog: gems/receipt/CHANGELOG.md\n",
    "packages:\n  - {prefix: \"@acme/invoice@\", changelog: CHANGELOG.md}\n",
    "packages:\n  - {prefix: -a/, changelog: CHANGELOG.md}\n  - {prefix: _9-/, changelog: a/CHANGELOG.md}\n",
    "packages:\n  - {prefix: invoice-, changelog: CHANGELOG.md}\n  - {prefix: gems/a.b/, changelog: CHANGELOG.md}\n",
    "record-command: |\n  bundle exec rake version\n",
    "title: Invoice\n",
    "title: \"\"\n",
    "release-without-tag: false\n",
    "tags-without-v: true\n",
    "tags-without-v: false\n",
    "tag-tested-commits-only: true\n",
    "tag-tested-commits-only: false\n",
    "build-cop: {}\n",
    "build-cop:\n  branches: [trunk, release/*]\n  per-push-workflow: per-push.yml\n  days: 0.5\n",
    "build-cop:\n  branches: []\n  per-push-workflow: \"\"\n  days: 400\n",
    "build-cop: {days: 1}\n",
    "build-cop: {days: 1.0e+2}\n",
    "build-cop: {branches: [\"release/[0-9].*\"]}\n",
    "title: Invoice\nbuild-cop: {days: 3}\n",
    "changelog: CHANGELOG.md\npackages: []\nrecord-command: \"\"\ntitle: \"\"\nrelease-without-tag: true\n",
    *OTHERS.flat_map { it::USABLE }
  ].freeze

  UNUSABLE = [
    "~\n",
    "[]\n",
    "settings\n",
    "1\n",
    "1: x\n",
    "changelog: CHANGELOG.md\nbranches: [trunk]\n",
    "changelog: 1\n",
    "changelog: \"\"\n",
    "changelog: ../CHANGELOG.md\n",
    "changelog: ./CHANGELOG.md\n",
    "changelog: docs/../CHANGELOG.md\n",
    "changelog: docs//CHANGELOG.md\n",
    "changelog: /CHANGELOG.md\n",
    "changelog: docs/\n",
    "packages: {}\n",
    "packages: invoice/ CHANGELOG.md\n",
    "packages: [invoice/]\n",
    "packages: [{prefix: invoice/}]\n",
    "packages: [{changelog: CHANGELOG.md}]\n",
    "packages: [{prefix: invoice/, changelog: CHANGELOG.md, title: Invoice}]\n",
    "packages: [{prefix: invoice/, changelog: ../CHANGELOG.md}]\n",
    "packages: [{prefix: 1, changelog: CHANGELOG.md}]\n",
    *BAD_PREFIXES.map do |prefix|
      "packages: [{prefix: #{prefix.dump}, changelog: CHANGELOG.md}]\n"
    end,
    "record-command: [bundle, exec, rake]\n",
    "title: 1\n",
    "title: null\n",
    "release-without-tag: \"true\"\n",
    "release-without-tag: null\n",
    "tags-without-v: \"true\"\n",
    "tags-without-v: null\n",
    "tag-tested-commits-only: \"true\"\n",
    "tag-tested-commits-only: null\n",
    "tags-without-v: []\n",
    "build-cop: ~\n",
    "build-cop: 1\n",
    "build-cop: []\n",
    "build-cop: {revert: true}\n",
    "build-cop: {ci-workflow: ci.yml}\n",
    "build-cop: {branches: trunk}\n",
    "build-cop: {branches: {}}\n",
    "build-cop: {branches: [1]}\n",
    "build-cop: {branches: [\"\"]}\n",
    "build-cop: {branches: [trunk release/*]}\n",
    "build-cop: {branches: [\"a\\tb\"]}\n",
    "build-cop: {branches: [\"a\\n\"]}\n",
    "build-cop: {branches: ~}\n",
    "build-cop: {per-push-workflow: 1}\n",
    "build-cop: {per-push-workflow: [per-push.yml]}\n",
    "build-cop: {per-push-workflow: ~}\n",
    "build-cop: {days: 0}\n",
    "build-cop: {days: -1}\n",
    "build-cop: {days: 400.5}\n",
    "build-cop: {days: 401}\n",
    "build-cop: {days: \"3\"}\n",
    "build-cop: {days: ~}\n",
    "build-cop: {days: true}\n",
    "build-cop: {days: [3]}\n",
    "build-cop: {days: .inf}\n",
    "build-cop: {days: .nan}\n",
    *OTHERS.flat_map { it::UNUSABLE }
  ].freeze
end
