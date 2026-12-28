# frozen_string_literal: true

require "test_helper"
require "support/pypi_connect_test_case"

class PyPIAccountChannelTest < PyPIConnectTestCase
  VALUES = <<~TEXT
    Under GitHub, give these values, and click Add:
      Project Name      acme-invoice
      Owner             acme
      Repository name   invoice
      Workflow name     ci.yml
      Environment name  pypi
  TEXT

  def test_gives_the_page_and_each_value_for_a_project_that_pypi_doesnt_have
    run = connect

    assert_equal 0, run.status
    assert_includes run.err, "acme-invoice:\nOpen #{url}/manage/account/publishing/\n#{VALUES}"
    assert_includes run.out, "acme-invoice: set up, as you said\n"
  end

  def test_gives_a_filled_in_page_for_a_project_that_pypi_has
    pypi_has("acme-invoice")

    assert_includes connect.err, "Open #{url}/manage/project/acme-invoice/settings/publishing/" \
                                 "?provider=github&owner=acme&repository=invoice&" \
                                 "workflow_filename=ci.yml&environment=pypi\n"
  end

  def test_reads_an_environment_that_the_job_gives_beside_other_settings
    cloned(".github/workflows/ci.yml" => JOB.sub("environment: pypi", "environment: {name: wheels, deployment: false}"))
    run = connect

    assert_includes run.err, "  Environment name  wheels\n"
    assert_includes run.out, "environment wheels: only those runs may use it\n"
  end

  def test_takes_a_persons_no
    run = connect(input: Keyboard.typing("no"))

    assert_equal 1, run.status
    assert_includes run.out, "acme-invoice: you said that PyPI doesn't list ci.yml for it\n"
  end

  def test_shows_the_plan_alone_in_a_dry_run
    run = connect("--dry-run", input: Keyboard.typing)

    assert_equal 0, run.status
    assert_includes run.out, "acme-invoice      wait while you open your account's page on PyPI, paste 5 values, and " \
                             "click Add\n#{Cutter::PyPIAccount::Plan::UNSEEN}\n"
    refute_includes run.err, "Press Enter"
  end

  def test_refuses_to_run_without_a_terminal
    run = connect(input: StringIO.new)

    assert_equal [2, "cutter: it asks for your word once PyPI has each project's publisher, and standard input is no " \
                     "terminal; run it in one"], [run.status, run.end]
  end
end
