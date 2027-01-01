# frozen_string_literal: true

require "test_helper"
require "support/npm_shell_test_case"

class NpmAccountShellTest < NpmShellTestCase
  def test_runs_npm_for_json_and_says_so_first
    assert_equal(["trust", "list", "invoice", "--registry", URL, "--json"], with_npm { it.run(%w[trust list invoice]) })
    assert_equal "Cutter: npm trust list invoice, to #{URL}\n", log.string
  end

  def test_shows_the_size_of_a_package_and_gives_npm_the_time_to_send_it
    with_npm do |shell|
      package = File.join(shell.home.folder, "invoice-0.4.0.tgz")
      File.binwrite(package, "x" * 1500)
      shell.run(["publish", package])
    end

    assert_equal ["Cutter: npm publish invoice-0.4.0.tgz (2 kB), to #{URL}\n", "60100"], [log.string, wait]
  end

  def test_reads_what_npm_answers
    with_npm(status: 1, out: "{\n\"error\": {\"code\": \"E403\"}\n}") { assert_equal "E403", it.run(%w[whoami]).code }
  end

  def test_reads_why_an_npm_failed_that_answered_nothing
    with_npm(status: 1, out: "", err: "npm error no network\n") do |shell|
      assert_equal "npm says: no network", shell.run(%w[whoami]).problem
    end
  end

  def test_gives_npms_version
    with_npm(out: "11.20.0\n") { assert_equal "11.20.0", it.version }
  end

  def test_logs_in_on_the_persons_terminal_and_keeps_the_login_at_home
    assert_equal ["login", "--registry", URL], with_npm(out: "") { assert it.log_in }
    assert_equal ["login"], kept
  end
end
