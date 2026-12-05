# frozen_string_literal: true

module VersionFilesDocuments
  # Settings files with version files, as SettingsDocuments lists them.
  USABLE = [
    <<~YAML,
      version-files:
        - {path: lib/invoice/version.rb, kind: version.rb}
        - {path: invoice.gemspec, kind: gemspec}
        - {path: package.json, kind: package.json}
        - {path: Cargo.toml, kind: Cargo.toml}
        - {path: pyproject.toml, kind: pyproject.toml}
    YAML
    "version-files:\n  - {path: VERSION, before: \"\", after: \"\"}\n",
    "version-files:\n  - {path: README.md, below: \"## Install\", before: 'tag: \"v', after: '\"'}\n",
    "version-files: []\n",
    "packages: []\nversion-files: [{path: VERSION, before: v, after: \"\"}]\n",
    <<~YAML
      packages:
        - prefix: invoice/
          changelog: CHANGELOG.md
          version-files:
            - {path: gems/invoice/lib/invoice/version.rb, kind: version.rb}
    YAML
  ].freeze

  UNUSABLE = [
    "version-files: {}\n",
    "version-files: [lib/invoice/version.rb]\n",
    "version-files: [{kind: version.rb}]\n",
    "version-files: [{path: ../version.rb, kind: version.rb}]\n",
    "version-files: [{path: \"\", kind: version.rb}]\n",
    "version-files: [{path: VERSION, kind: setup.py}]\n",
    "version-files: [{path: VERSION, kind: 1}]\n",
    "version-files: [{path: VERSION, kind: version.rb, before: v}]\n",
    "version-files: [{path: VERSION, kind: version.rb, below: \"#\"}]\n",
    "version-files: [{path: VERSION}]\n",
    "version-files: [{path: VERSION, before: v}]\n",
    "version-files: [{path: VERSION, after: v}]\n",
    "version-files: [{path: VERSION, before: 1, after: v}]\n",
    "version-files: [{path: VERSION, before: \"v\\n\", after: \"\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\\r\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", below: \"\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", below: \"a\\nb\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", pattern: x}]\n",
    "packages: [{prefix: a/, changelog: a.md}]\nversion-files: [{path: VERSION, kind: version.rb}]\n",
    "packages: [{prefix: a/, changelog: a.md, version-files: [{path: VERSION}]}]\n"
  ].freeze
end
