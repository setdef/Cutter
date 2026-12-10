# frozen_string_literal: true

require "cutter/version_file"

module KindFiles
  # The texts at 1.4.5 of the version files of four kinds Cutter ships, each
  # at a path named as its kind, for a package named `invoice`.
  BEFORE = { "version.rb" => "VERSION = \"1.4.5\"\n", "pyproject.toml" => "[project]\nversion = \"1.4.5\"\n",
             "Cargo.toml" => "[package]\nversion = \"1.4.5\"\n", "package.json" => "\"version\": \"1.4.5\"\n" }.freeze
  BETA = Cutter::Version.parse("2.0.0-beta.1")

  def self.of(kind) = Cutter::VersionFile.declared({ "path" => kind, "kind" => kind, "name" => "invoice" })

  def self.written(version) = BEFORE.to_h { |kind, text| [kind, of(kind).first.written(text, version)] }

  def self.reading(kind, version) = of(kind).first.reading(BEFORE.fetch(kind).sub("1.4.5", version))
end
