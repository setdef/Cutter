# frozen_string_literal: true

require "test_helper"
require "support/tap_test_case"

class HomebrewTapRefusedTest < TapTestCase
  class Refused
    def self.with
      # GitHub takes no push with this key. Each test's tap is in the folder
      # for temporary files, whose path begins with "/" or with a drive.
      yield ["-c", "url.nowhere.insteadOf=#{Dir.tmpdir}"]
    end
  end

  FAULTS = ["for linux on intel", "for linux on arm", "for tahoe on intel", "for tahoe on arm"].freeze
  UNREAD = "Formula/invoice.rb is there, and has no address of a release of acme/invoice that Cutter can read; write " \
           "each address in it whole"

  def test_puts_no_formula_with_a_fault_that_the_one_there_doesnt_have
    faults = ->(text) { text.include?("v1.3.0") ? ["old fault", "new fault"] : ["old fault"] }

    assert_equal(FAULTS.map { "Formula/invoice.rb: new fault, #{it}" }, refused(faults:))
  end

  def test_puts_no_first_formula_with_a_fault
    assert_equal(FAULTS.map { "Formula/invoice.rb: a fault, #{it}" },
                 refused({ "README.md" => "x" }, faults: ->(_text) { ["a fault"] }))
  end

  def test_leaves_a_file_that_is_there_and_has_no_address_it_can_read
    assert_equal [UNREAD], refused({ InvoiceFormula::PATH => "class Invoice < Formula\nend\n" })
  end

  def test_files_an_issue_for_a_release_with_nothing_for_homebrew
    assert_equal ["the release v1.3.0 has no file that a program is installed from there"],
                 refused({ "README.md" => "x" }, files: { "invoice-1.3.0.gem" => "gem" })
  end

  def test_files_an_issue_for_a_release_that_github_hasnt_published
    assert_equal ["GitHub has no published release of v1.3.0"], refused(files: nil)
    assert_equal ["Cutter can't publish `v1.3.0` to Homebrew"], ran.issues.first
  end

  def test_files_an_issue_when_github_fails
    assert_equal ["GitHub answered 502"], refused(files: Cutter::GitHub::Error.new("GitHub answered 502"))
  end

  def test_files_an_issue_when_git_cant_push_with_the_key
    assert_equal [Cutter::Recipes::DeployKey::REFUSED], refused(key: Refused)
  end

  private

  def refused(files = THERE, **)
    RecipeServer.serve(files) do |server|
      publish(server, **)

      assert_equal 1, server.shas.size
    end
    ran.warnings.map { it.delete_prefix("Cutter can't publish v1.3.0 to Homebrew: ") }
  end
end
