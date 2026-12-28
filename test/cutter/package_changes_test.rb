# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/changed_files"
require "cutter/package_changes"
require "cutter/packages"

class PackageChangesTest < Minitest::Test
  LINES = "invoice/ gems/invoice/CHANGELOG.md\npdf/ gems/invoice/pdf/CHANGELOG.md\ntax/ docs/tax.md\nvat/ docs/vat.md\n"

  def test_takes_a_file_for_the_innermost_package_around_it
    assert_equal ["pdf/"], owners("gems/invoice/pdf/lib/pdf.rb")
  end

  def test_takes_a_file_beside_an_inner_package_for_the_outer_one
    assert_equal ["invoice/"], owners("gems/invoice/lib/invoice.rb")
  end

  def test_takes_a_changelog_for_its_own_package_alone
    assert_equal ["vat/"], owners("docs/vat.md")
  end

  def test_takes_a_file_beside_two_changelogs_for_both_packages
    assert_equal ["tax/", "vat/"], owners("docs/rates.csv")
  end

  def test_takes_a_file_outside_every_folder_for_every_package
    assert_equal ["invoice/", "pdf/", "tax/", "vat/"], owners("gems/invoices.rb")
  end

  def test_takes_no_change_for_a_package_when_no_file_changed
    assert_empty owners
  end

  def test_takes_a_list_github_may_have_cut_short_for_every_package
    assert_equal ["invoice/", "pdf/", "tax/", "vat/"], owners("docs/vat.md", listed: 3000)
  end

  def test_takes_every_file_for_a_repositorys_one_project
    sole = Cutter::Packages.read("", "docs/CHANGELOG.md")

    assert Cutter::PackageChanges.new(sole, sole.to_a.first).in?(Cutter::BuildCop::ChangedFiles.new(["lib/a.rb"]))
  end

  private

  def owners(*paths, listed: paths.size)
    files = Cutter::BuildCop::ChangedFiles.new(paths, listed:)
    packages = Cutter::Packages.read(LINES, "")
    packages.to_a.select { Cutter::PackageChanges.new(packages, it).in?(files) }.map(&:prefix)
  end
end
