# frozen_string_literal: true

module LockfileTexts
  GEMFILE_LOCK = <<~LOCK
    PATH
      remote: .
      specs:
        invoice (0.3.2)

    GEM
      specs:
        rake (0.3.2)

    CHECKSUMS
      invoice (0.3.2)
      rake (0.3.2) sha256=ab
  LOCK
  CARGO_LOCK = <<~LOCK
    [[package]]
    name = "csv"
    version = "0.3.2"

    [[package]]
    name = "invoice"
    version = "0.3.2"
  LOCK
  UV_LOCK = <<~LOCK
    [[package]]
    name = "invoice-tools"
    version = "0.3.2"
    source = { editable = "." }
  LOCK
  PACKAGE_LOCK = <<~LOCK
    {
      "name": "invoice",
      "version": "0.3.2",
      "packages": {
        "": {
          "name": "invoice",
          "version": "0.3.2"
        },
        "node_modules/left-pad": {
          "version": "0.3.2"
        }
      }
    }
  LOCK
end
