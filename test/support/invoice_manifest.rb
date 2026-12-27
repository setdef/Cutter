# frozen_string_literal: true

require "support/recipe_example"
require "cutter/scoop/manifest"

module InvoiceManifest
  extend RecipeExample

  # A manifest as a person writes it, for the release 1.2.0 of acme/invoice.
  # Each hash is one letter, repeated.
  TEXT = RecipeExample.hashed(<<~JSON).freeze
    {
        "##": "Ada's note: keep the whole folder.",
        "version": "1.2.0",
        "description": "Sends invoices",
        "homepage": "https://github.com/acme/invoice",
        "license": "MIT",
        "architecture": {
            "64bit": {
                "url": "https://github.com/acme/invoice/releases/download/v1.2.0/invoice-x64-mingw-ucrt.zip",
                "hash": "<a>",
                "extract_dir": "invoice-x64-mingw-ucrt"
            },
            "arm64": {
                "url": [
                    "https://github.com/acme/invoice/releases/download/v1.2.0/invoice-1.2.0-arm64.zip",
                    "https://example.com/fonts-1.2.0.zip"
                ],
                "hash": ["sha256:<b>", "<c>"],
                "extract_dir": ["invoice-1.2.0-arm64", "fonts-9"]
            }
        },
        "bin": "invoice.exe",
        "autoupdate": {
            "url": "https://github.com/acme/invoice/releases/download/v$version/invoice-x64-mingw-ucrt.zip"
        }
    }
  JSON
  RECIPE = Cutter::Scoop::Manifest
  AT = "bucket/%s.json"
  PATH = "bucket/invoice.json"
  FILES = %w[invoice-x64-mingw-ucrt.zip invoice-1.3.0-arm64.zip].freeze
end
