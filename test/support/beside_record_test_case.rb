# frozen_string_literal: true

require "support/record_step_test_case"

class BesideRecordTestCase < RecordStepTestCase
  # Cutter released v0.4.0 from a version commit that no branch holds, on the
  # commit before trunk's TIP, which has another page.
  TIP = "c0ffee0".ljust(40, "0").freeze
  GEM = "lib/invoice/version.rb"
  PAGE = %(tag: "v0.3.2"\ntag: "v0.1.0"\n)
  # PAGE once the record commit has brought the version.
  BROUGHT = %(tag: "v0.4.0"\ntag: "v0.1.0"\n)
  FILES = { "CHANGELOG.md" => InvoiceChangelog::TAGGED, GEM => %(VERSION = "0.3.2"\n),
            "docs/later.md" => PAGE }.freeze

  def initialize(name)
    super
    @files = FILES
    @settings = <<~YAML
      version-files:
        - {path: lib/invoice/version.rb, kind: version.rb}
        - {paths: docs/*.md, before: 'tag: "v', after: '"'}
    YAML
  end

  private

  def record_with(changed = {}) = record_on(FakeCheckout.new(@files.merge(changed)))

  def record_on(checkout)
    @checkout = checkout
    passed = "5b0c1d2".ljust(40, "0")
    hold(trunk: [InvoiceRepository::RELEASED, passed, TIP], beside: { InvoiceRepository::TAGGED => passed })
    record
  end

  def hold(**)
    held = InvoiceRepository::HELD
    files = { ["CHANGELOG.md", TIP] => InvoiceChangelog::TAGGED,
              [".config/cutter.yml", InvoiceRepository::TAGGED] => @settings,
              [GEM, InvoiceRepository::TAGGED] => %(VERSION = "0.4.0"\n) }
    @github = FakeGitHub.new(**held, **, files: held.fetch(:files).merge(files))
  end
end
