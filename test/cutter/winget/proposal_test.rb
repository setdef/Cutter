# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalTest < WinGetTestCase
  OPENED = ["POST #{WinGetAnswers::FORK}/git/trees", "POST #{WinGetAnswers::FORK}/git/commits",
            "POST #{WinGetAnswers::FORK}/git/refs", "POST #{WinGetAnswers::THERE}/pulls"].freeze

  def test_opens_a_request_for_a_version
    github.published("0.3.0")

    assert_equal ["Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}", OPENED], [propose("0.4.0"), writes]
  end

  def test_names_the_package_and_the_version_in_the_title
    github.published("0.3.0")
    propose("0.4.0")

    assert_equal({ "title" => "New version: Acme.Invoice version 0.4.0", "head" => "acme-bot:#{MAIN}",
                   "base" => "master" }, asked.except("body"))
  end

  def test_adds_the_version_alone_to_what_the_fork_has
    github.published("0.2.0", "0.3.0")
    propose("0.4.0")
    text = "PackageVersion: 0.4.0\nInstallerUrl: https://github.com/acme/invoice/releases/download/v0.4.0/" \
           "invoice-x64-mingw-ucrt.zip\nInstallerSha256: #{WinGetFiles::DIGEST.upcase}\n"

    assert_equal({ "base_tree" => "roots",
                   "tree" => [{ "path" => "#{WinGetAnswers::FOLDER}/0.4.0/Acme.Invoice.installer.yaml",
                                "content" => text, "mode" => "100644", "type" => "blob" }] }, grown)
  end

  def test_writes_the_first_manifests_of_a_package
    propose("0.4.0")

    assert_equal ["New package: Acme.Invoice version 0.4.0", 3],
                 [asked.fetch("title"), grown.fetch("tree").size]
  end
end
