# frozen_string_literal: true

require "test_helper"
require "support/winget_test_case"

class WinGetProposalTest < WinGetTestCase
  OPENED = ["POST #{FORK}/git/trees", "POST #{FORK}/git/commits", "POST #{REFS}", "POST #{THERE}/pulls"].freeze

  def test_opens_a_request_for_a_version
    published("0.3.0")

    assert_equal ["Microsoft reviews Acme.Invoice 0.4.0: #{ADDRESS}", OPENED], [propose("0.4.0"), writes]
  end

  def test_names_the_package_and_the_version_in_the_title
    published("0.3.0")
    propose("0.4.0")

    assert_equal({ "title" => "New version: Acme.Invoice version 0.4.0", "head" => "acme-bot:#{MAIN}",
                   "base" => "master" }, sent("POST #{THERE}/pulls").except("body"))
  end

  def test_adds_the_version_alone_to_what_the_fork_has
    published("0.2.0", "0.3.0")
    propose("0.4.0")
    text = "PackageVersion: 0.4.0\nInstallerUrl: https://github.com/acme/invoice/releases/download/v0.4.0/" \
           "invoice-x64-mingw-ucrt.zip\nInstallerSha256: #{DIGEST.delete_prefix('sha256:').upcase}\n"

    assert_equal({ "base_tree" => "roots",
                   "tree" => [{ "path" => "#{FOLDER}/0.4.0/Acme.Invoice.installer.yaml", "content" => text,
                                "mode" => "100644", "type" => "blob" }] }, sent("POST #{FORK}/git/trees"))
  end

  def test_writes_the_first_manifests_of_a_package
    propose("0.4.0")

    assert_equal ["New package: Acme.Invoice version 0.4.0", 3],
                 [sent("POST #{THERE}/pulls").fetch("title"), sent("POST #{FORK}/git/trees").fetch("tree").size]
  end

  def test_leaves_a_version_that_winget_has
    published("0.4.0")

    assert_equal ["WinGet has Acme.Invoice 0.4.0.", []], [propose("0.4.0"), writes]
  end

  def test_leaves_a_version_older_than_the_newest
    published("0.5.0")

    assert_equal ["WinGet has or gets a newer version than Acme.Invoice 0.4.1.", []], [propose("0.4.1"), writes]
  end

  def test_stops_when_winget_refuses_the_manifests
    failure = assert_raises(Cutter::WinGet::Unready) do
      propose("0.4.0", check: "puts 'ManifestValidationFail', 'no License'; exit 41")
    end

    assert_equal ["winget validate refused the manifests: ManifestValidationFail no License", []],
                 [failure.message, writes]
  end

  def test_takes_manifests_that_winget_warns_about
    propose("0.4.0", check: "exit 40")

    assert_equal OPENED, writes
  end

  def test_stops_without_a_fork
    stand_in.on("GET #{FORK}/git/ref/heads/master", {}, 404)

    failure = assert_raises(Cutter::GitHub::Error) { propose("0.4.0") }

    assert_equal "there is no repository acme-bot/winget-pkgs on GitHub", failure.message
  end
end
