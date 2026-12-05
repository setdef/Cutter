# frozen_string_literal: true

module Lockfiles
  # As Bundler 4.0.20 locks a gem whose Gemfile names its gemspec.
  GEMFILE_LOCK = <<~LOCK
    PATH
      remote: .
      specs:
        invoice (0.3.2)
          rake (>= 13.0)

    GEM
      remote: https://rubygems.org/
      specs:
        rake (13.4.2)

    PLATFORMS
      ruby

    DEPENDENCIES
      invoice!
      rake (~> 13.0)

    CHECKSUMS
      invoice (0.3.2)
      rake (13.4.2) sha256=0a5f

    BUNDLED WITH
      4.0.20
  LOCK
  # As Cargo 1.99.1 locks a crate with one dependency.
  CARGO_LOCK = <<~LOCK
    version = 4

    [[package]]
    name = "invoice"
    version = "0.3.2"
    dependencies = [
     "itoa",
    ]

    [[package]]
    name = "itoa"
    version = "1.0.19"
  LOCK
  # As uv 0.13.8 locks a project named `Invoice_Tools`.
  UV_LOCK = <<~LOCK
    version = 1
    revision = 5

    [[package]]
    name = "invoice-tools"
    version = "0.3.2"
    source = { editable = "." }

    [[package]]
    name = "six"
    version = "1.17.0"
  LOCK
  # As npm 11.20.0 locks a package with one dependency.
  PACKAGE_LOCK = <<~JSON
    {
      "name": "invoice",
      "version": "0.3.2",
      "lockfileVersion": 3,
      "requires": true,
      "packages": {
        "": {
          "name": "invoice",
          "version": "0.3.2",
          "dependencies": {
            "left-pad": "1.3.0"
          }
        },
        "node_modules/left-pad": {
          "version": "1.3.0"
        }
      }
    }
  JSON
end
