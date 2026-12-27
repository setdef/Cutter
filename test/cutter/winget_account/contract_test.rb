# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountContractTest < ConnectWinGetTestCase
  def test_shows_the_settings_that_a_project_lacks
    connect(files: FILES.except(".config/cutter.yml"))

    assert_equal 2, status
    assert_includes err, "  winget:\n    package: Acme.Invoice\n    account: acme-bot\n"
  end

  def test_shows_the_job_that_a_project_lacks
    connect(files: FILES.except(WORKFLOW))

    assert_equal 2, status
    assert_includes err, "      account-token: ${{ secrets.WINGET_TOKEN }}\n"
  end

  def test_refuses_a_job_whose_token_any_branch_could_read
    connect(files: { **FILES, WORKFLOW => JOB.sub(/^ +environment: winget\n/, "") })

    assert_equal 2, status
    assert_includes err, "the job in .github/workflows/ci.yml names no environment"
  end
end
