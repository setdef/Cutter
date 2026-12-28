# frozen_string_literal: true

module PlainValueDocuments
  # Settings files with plain values that YAML 1.1, which Psych follows, and
  # YAML 1.2, which an editor follows, read differently, for
  # SettingsDocuments to take in. Cutter's check and the schema both judge
  # the value Psych gives, so they agree on each.
  #
  # Plain values, by what Psych reads them as: `yes` as true, `1:30` as 5400,
  # and `0o17` and `1e3` as strings. A plain date or symbol is no value of
  # Psych's: its `safe_load` refuses the class.
  PLAIN = {
    string: %w[y n 0O17 0X1A = nan inf 0o17 1e3 1E3 +12e03 -2E+05],
    other: ["~", "null", "Null", "NULL", "nUll", "", "1:30", "-1:30", "1:30.5", "0b101", "1_000", "017", "0x1A", "-19",
            ".5", "1.", ".inf", "-.Inf", "+.INF", ".nan", ".NaN"],
    boolean: %w[true True TRUE false False FALSE yes no on off Yes NO On OFF tRue fAlse]
  }.freeze

  def self.rows(usable, settings)
    # A file for each key of `settings` and each plain value in PLAIN of
    # the kind beside the key, with the value under the key, and `usable`
    # beside each file.
    settings.flat_map { |key, kind| PLAIN.fetch(kind).map { ["#{key}: #{it}\n", usable] } }.to_h
  end

  # Each file, with whether a project can use it.
  FILES = {
    **rows(true, "record-command" => :string),
    **rows(false, "record-command" => :other),
    **rows(false, "record-command" => :boolean),
    "changelog: 0o17\nrecord-command: 1e3\n" => true,
    "packages: [{prefix: 1e3, changelog: 0o17}]\n" => true,
    "%YAML 1.1\n---\nbackports: {before-1.0: yes}\n" => true,
    "changelog: 017\n" => false,
    "packages: [{prefix: 1_000, changelog: CHANGELOG.md}]\n" => false,
    "yes: x\n" => false,
    "on: [push]\n" => false
  }.freeze

  USABLE = FILES.select { |_, usable| usable }.keys.freeze

  UNUSABLE = (FILES.keys - USABLE).freeze
end
