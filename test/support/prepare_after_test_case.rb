# frozen_string_literal: true

require "support/prepare_test_case"

class PrepareAfterTestCase < PrepareTestCase
  # A run for trunk once v0.4.0 is out.
  # Its commit dated its section, as each that prepare makes does.
  OUT = "3e1d2c4".ljust(40, "0").freeze

  private

  def after(changelog, changed = ["lib/invoice.rb"], messages: {})
    texts = { ["CHANGELOG.md", OUT] => InvoiceChangelog::RECORDED, ["lib/version.rb", OUT] => "VERSION = \"0.4.0\"\n",
              ["CHANGELOG.md", TIP] => changelog, ["lib/version.rb", TIP] => "VERSION = \"0.4.0\"\n",
              ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED }
    scene.checkout = FakeCheckout.new({ "CHANGELOG.md" => changelog, "lib/version.rb" => "VERSION = \"0.4.0\"\n" })
    scene.github = FakeGitHub.new(trunk: [RELEASED, OUT, TIP], tags: { "v0.3.2" => RELEASED, "v0.4.0" => OUT },
                                  releases: %w[v0.3.2 v0.4.0], files: texts,
                                  changed: { TIP => changed, OUT => ["CHANGELOG.md"] },
                                  messages: { OUT => "chore: release v0.4.0", **messages })
  end
end
