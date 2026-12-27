# frozen_string_literal: true

module WinGetDocuments
  # Settings files of the `winget` keys, for SettingsDocuments to take in.
  PACKAGES = ->(*wingets) { wingets.map.with_index { |own, at| "  - {prefix: p#{at}/, changelog: a.md#{own}}\n" }.join }

  USABLE = [
    "winget: {package: Acme.Invoice, account: acme-bot}\n",
    "winget: {package: Acme.Invoice.Beta, account: a}\npackages: []\n",
    "winget: {account: acme-bot}\npackages:\n#{PACKAGES.call(', winget: {package: Acme.Invoice}', '')}"
  ].freeze

  UNUSABLE = [
    "winget: Acme.Invoice\n",
    "winget: {package: Acme.Invoice}\n",
    "winget: {account: acme-bot}\n",
    "winget: {package: Invoice, account: acme-bot}\n",
    "winget: {package: Acme.Invoice/../x, account: acme-bot}\n",
    "winget: {package: 1.2, account: acme-bot}\n",
    "winget: {package: Acme.Invoice, account: acme/bot}\n",
    "winget: {package: Acme.Invoice, account: acme--bot}\n",
    "winget: {package: Acme.Invoice, account: 1}\n",
    "winget: {package: Acme.Invoice, account: acme-bot, title: Invoice}\n",
    "winget: {package: Acme.Invoice, account: acme-bot}\npackages:\n#{PACKAGES.call('')}",
    "packages:\n#{PACKAGES.call(', winget: {package: Acme.Invoice}')}",
    "winget: {account: acme-bot}\npackages:\n#{PACKAGES.call(', winget: {}')}",
    "winget: {account: acme-bot}\npackages:\n#{PACKAGES.call(', winget: {package: Acme.Invoice, account: b}')}"
  ].freeze
end
