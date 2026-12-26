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
        - {path: Gemfile.lock, kind: Gemfile.lock, name: invoice}
        - {path: Cargo.lock, kind: Cargo.lock, name: invoice}
        - {path: uv.lock, kind: uv.lock, name: Invoice_Tools}
        - {path: package-lock.json, kind: package-lock.json}
    YAML
    "version-files:\n  - {path: VERSION, before: \"\", after: \"\"}\n",
    "version-files:\n  - {path: README.md, below: \"## Install\", before: 'tag: \"v', after: '\"'}\n",
    "version-files:\n  - {paths: docs/**/*.md, before: 'tag: \"v', after: '\"'}\n",
    "version-files:\n  - {paths: \"**\", below: \"## Install\", before: \"\", after: \"\"}\n",
    "version-files: []\n",
    "packages: []\nversion-files: [{path: VERSION, before: v, after: \"\"}]\n",
    *["{paths: \"{package}/*.md\", before: v, after: \"\"}", "{paths: a, before: \"{package}\", after: \"\"}",
      "{paths: a, before: \"\", after: \"{package}\"}", "{path: a, below: \"{package}\", before: \"\", after: \"\"}",
      "{path: \"{package}/package.json\", kind: package.json}"].map do |entry|
      "packages: [{prefix: a/, changelog: a.md}]\nversion-files: [#{entry}]\n"
    end,
    "packages: [{prefix: a/, changelog: a.md}]\nversion-files: []\n",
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
    "version-files: [{paths: 1, before: v, after: \"\"}]\n",
    "version-files: [{paths: \"\", before: v, after: \"\"}]\n",
    "version-files: [{paths: /docs/*.md, before: v, after: \"\"}]\n",
    "version-files: [{paths: ../*.md, before: v, after: \"\"}]\n",
    "version-files: [{paths: docs/, before: v, after: \"\"}]\n",
    "version-files: [{path: a.md, paths: docs/*.md, before: v, after: \"\"}]\n",
    "version-files: [{paths: \"*.json\", kind: package.json}]\n",
    "version-files: [{paths: docs/*.md, before: v}]\n",
    "version-files: [{paths: docs/*.md, before: v, after: \"\", name: invoice}]\n",
    "version-files: [{before: v, after: \"\"}]\n",
    "version-files: [{path: VERSION, kind: 1}]\n",
    "version-files: [{path: VERSION, kind: version.rb, before: v}]\n",
    "version-files: [{path: VERSION, kind: version.rb, below: \"#\"}]\n",
    "version-files: [{path: VERSION}]\n",
    "version-files: [{path: Cargo.lock, kind: Cargo.lock}]\n",
    "version-files: [{path: Cargo.lock, kind: Cargo.lock, name: \"\"}]\n",
    "version-files: [{path: Cargo.lock, kind: Cargo.lock, name: \"a\\nb\"}]\n",
    "version-files: [{path: Cargo.lock, kind: Cargo.lock, name: 1}]\n",
    "version-files: [{path: package-lock.json, kind: package-lock.json, name: invoice}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", name: invoice}]\n",
    "version-files: [{path: VERSION, before: v}]\n",
    "version-files: [{path: VERSION, after: v}]\n",
    "version-files: [{path: VERSION, before: 1, after: v}]\n",
    "version-files: [{path: VERSION, before: \"v\\n\", after: \"\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\\r\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", below: \"\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", below: \"a\\nb\"}]\n",
    "version-files: [{path: VERSION, before: v, after: \"\", pattern: x}]\n",
    "packages: [{prefix: a/, changelog: a.md}]\nversion-files: [{path: VERSION, kind: version.rb}]\n",
    "packages: [{prefix: a/, changelog: a.md}]\nversion-files: [{paths: a, before: \"{pkg}\", after: \"\"}]\n",
    "packages: [{prefix: a/, changelog: a.md}]\nversion-files: " \
    "[{path: uv.lock, kind: uv.lock, name: \"{package}\"}]\n",
    "packages: [{prefix: a/, changelog: a.md, version-files: [{path: VERSION}]}]\n"
  ].freeze
end
