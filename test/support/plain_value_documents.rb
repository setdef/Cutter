# frozen_string_literal: true

module PlainValueDocuments
  # Settings files whose plain values YAML 1.1 read otherwise than YAML
  # 1.2's core schema does, for SettingsDocuments to take in.
  #
  # Plain values, by what YAML 1.2's core schema resolves them to, where
  # YAML 1.1 read many of them otherwise: `yes` as true, `1:30` as 5400,
  # `2026-12-03` as a date, and `0o17` and `1e3` as strings.
  PLAIN = {
    string: %w[yes no on off y n Yes NO On OFF tRue fAlse nUll 1:30 -1:30 1:30.5 0b101 1_000 0O17 0X1A 2026-12-03
               2026-12-03T10:00:00Z :invoice = nan inf],
    other: ["~", "null", "Null", "NULL", "", "true", "False", "TRUE", "017", "0o17", "0x1A", "-19", "1e3", "1E3",
            "+12e03", "-2E+05", ".5", "1.", ".inf", "-.Inf", "+.INF", ".nan", ".NaN"],
    boolean: %w[true True TRUE false False FALSE]
  }.freeze

  def self.rows(usable, settings)
    # A file for each key of `settings` and each plain value in PLAIN of
    # the kind beside the key, with the value under the key, and `usable`
    # beside each file.
    settings.flat_map { |key, kind| PLAIN.fetch(kind).map { ["#{key}: #{it}\n", usable] } }.to_h
  end

  # Each file, with whether a project can use it.
  FILES = {
    **rows(true, "title" => :string, "release-without-tag" => :boolean),
    **rows(false, "title" => :other, "release-without-tag" => :string),
    "changelog: no\nrecord-command: on\n" => true,
    "packages: [{prefix: on, changelog: no}]\n" => true,
    "%YAML 1.1\n---\ntitle: yes\n" => true,
    "build-cop: {days: 0o17}\n" => true,
    "build-cop: {days: 0x10}\n" => true,
    "build-cop: {branches: [yes, on], per-push-workflow: no}\n" => true,
    "changelog: 0o17\n" => false,
    "packages: [{prefix: 1e3, changelog: CHANGELOG.md}]\n" => false,
    "yes: x\n" => false,
    "on: [push]\n" => false,
    "build-cop: {days: 1:30}\n" => false,
    "build-cop: {days: yes}\n" => false
  }.freeze

  USABLE = FILES.select { |_, usable| usable }.keys.freeze

  UNUSABLE = (FILES.keys - USABLE).freeze
end
