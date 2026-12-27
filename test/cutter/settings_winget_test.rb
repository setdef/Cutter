# frozen_string_literal: true

require "test_helper"
require "cutter/settings_text"
require "support/winget_documents"

class SettingsWinGetTest < Minitest::Test
  ENROLLED = lambda do |text|
    READ.call(text).winget.then { |winget| [winget.account, winget.packages.transform_values(&:to_s)] }
  end
  READ = ->(text) { Cutter::SettingsText.new(text).settings }

  def test_reads_the_package_and_the_account_of_one_project
    assert_equal ["acme-bot", { "" => "Acme.Invoice" }], ENROLLED.call(WinGetDocuments::USABLE.fetch(0))
  end

  def test_reads_the_packages_of_a_repository_that_are_on_winget
    assert_equal ["acme-bot", { "p0/" => "Acme.Invoice" }], ENROLLED.call(WinGetDocuments::USABLE.fetch(2))
  end

  def test_reads_none_without_the_setting
    assert_predicate READ.call("title: Invoice\n").winget, :none?
  end

  def test_says_where_to_give_the_account_once
    assert_equal "packages[0].winget #{Cutter::WinGetEntries::ACCOUNTLESS}",
                 READ.call("packages:\n#{WinGetDocuments::PACKAGES.call(', winget: {package: Acme.Invoice}')}").problem
  end

  def test_refuses_one_app_for_two_packages
    entries = %w[Acme.Invoice acme.invoice].map { ", winget: {package: #{it}}" }

    assert_equal "packages[1].winget.package #{Cutter::WinGetEntries::TWICE}",
                 READ.call("winget: {account: a}\npackages:\n#{WinGetDocuments::PACKAGES.call(*entries)}").problem
  end
end
