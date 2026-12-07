# frozen_string_literal: true

module TwoPackageLines
  # A repository of two gems, invoice/ and receipt/, each released at 1.0.3
  # and 1.1.0, with a line release/1.0 below 1.1.0.
  SETTINGS = <<~YAML
    packages:
      - {prefix: invoice/, changelog: CHANGELOG.md}
      - {prefix: receipt/, changelog: CHANGELOG.md}
  YAML
  TIP = "a" * 40
  LINES = { "invoice/release/1.0" => TIP, "receipt/release/1.0" => TIP }.freeze

  def self.held(policy, older, newer)
    tags = { "invoice/v1.0.3" => older, "invoice/v1.1.0" => newer, "receipt/v1.0.3" => older,
             "receipt/v1.1.0" => newer }
    { settings: "#{SETTINGS}#{policy}", tags:, releases: tags.keys, tips: LINES, branches: LINES }
  end
end
