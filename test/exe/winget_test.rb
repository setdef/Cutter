# frozen_string_literal: true

require "test_helper"
require "support/winget_run"

class WinGetExeTest < Minitest::Test
  RUN = WinGetRun.run

  def test_proposes_the_release_from_the_accounts_fork
    assert_equal [0, "::notice::Microsoft reviews Acme.Invoice 0.4.0: #{WinGetAnswers::PULL.fetch('html_url')}\n"],
                 [RUN.status, RUN.out]
  end

  def test_has_winget_check_the_manifests_first
    assert_match(/^PackageVersion: 0\.4\.0$.*^InstallerSha256: #{WinGetFiles::DIGEST.upcase}$/m, RUN.checked)
  end

  def test_never_writes_a_token
    assert_empty(%w[run-token account-token from-environment].select { RUN.output.include?(it) })
  end
end
