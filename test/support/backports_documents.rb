# frozen_string_literal: true

module BackportsDocuments
  # Settings files with a backport policy, for SettingsDocuments, each with
  # whether a project can use it. No count here is `.inf` or `.nan`: the
  # schema reads a count as an integer, and json_schemer raises
  # FloatDomainError for a number that isn't finite there, so only Cutter's
  # own tests judge those.
  USABLE = [
    "backports: {}\n",
    "backports:\n  fixed:\n    - newest-minors: 1\n  security:\n    - newest-majors: 2\n    " \
    "- released-within-days: 365\n  end-of-life:\n    release/1.0: \"2027-06-30\"\n    " \
    "invoice/release/2.1: \"2027-01-01\"\n",
    "backports: {fixed: [], security: [], end-of-life: {}}\n",
    "backports: {security: [{released-within-days: 3.0e+2}]}\n",
    "backports: {end-of-life: {\"@acme/invoice@release/1.0\": \"2027-12-31\"}}\n",
    "backports: {end-of-life: {release/0.11: \"2027-06-30\", invoice/release/0.9: \"2027-01-01\"}}\n",
    "backports: {end-of-life: {invoice-release/1.10: \"2028-02-29\", release/release/1.0: \"2027-01-01\"}}\n"
  ].freeze

  UNUSABLE = [
    "backports: []\n",
    "backports: ~\n",
    "backports: {feature: []}\n",
    "backports: {fixed: {newest-minors: 1}}\n",
    "backports: {fixed: [newest-minors]}\n",
    "backports: {fixed: [{}]}\n",
    "backports: {fixed: [{newest-minors: 1, newest-majors: 1}]}\n",
    "backports: {fixed: [{oldest-minors: 1}]}\n",
    *["0", "-1", "1.5", "\"2\"", "~", "true", "[1]"].map { "backports: {security: [{newest-majors: #{it}}]}\n" },
    "backports: {end-of-life: []}\n",
    *["release/1.0.1", "release/00.9", "release/1.01", "release/01.0", "trunk", "-/release/1.0", "../release/1.0",
      "@/release/1.0", "invoice release/1.0", "release/1.0\\n"]
      .map { "backports: {end-of-life: {\"#{it}\": \"2027-01-01\"}}\n" },
    *["\"2027-02-30\"", "\"2027-1-01\"", "27-01-01", "\"2027-01-01T00:00:00Z\"", "\"\"", "20270101", "~"]
      .map { "backports: {end-of-life: {release/1.0: #{it}}}\n" }
  ].freeze
end
