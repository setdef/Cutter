# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepIssuesTest < WinGetStepTestCase
  def test_files_an_issue_for_a_release_without_an_app
    released("v0.4.0", "invoice-0.4.0.gem")
    run_step("" => "v0.4.0")

    assert_equal ["Cutter can't publish `v0.4.0` to WinGet"], desk.concerns.map(&:title)
    assert_includes told, "the release #{Cutter::WinGet::Installers::NONE}"
  end

  def test_files_an_issue_for_a_release_that_github_hasnt_published
    stand_in.on("GET /repos/acme/invoice/releases/tags/v0.4.0", {}, 404)
    run_step("" => "v0.4.0")

    assert_includes told, "GitHub has no published release of v0.4.0"
  end

  def test_files_an_issue_for_a_license_that_github_cant_name
    stand_in.on("GET /repos/acme/invoice", { html_url: "https://github.com/acme/invoice",
                                             description: "Prints invoices", license: { spdx_id: "NOASSERTION" } })
    run_step("" => "v0.4.0")

    assert_includes told, "GitHub finds no license in https://github.com/acme/invoice, and WinGet asks for one"
  end
end
