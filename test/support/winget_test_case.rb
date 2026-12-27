# frozen_string_literal: true

require "rbconfig"
require "cutter/winget/candidate"
require "cutter/winget/check"
require "cutter/winget/identifier"
require "cutter/winget/proposal"
require "support/client_test_case"
require "support/winget_files"

class WinGetTestCase < ClientTestCase
  # The names on GitHub of Microsoft's repository and of an account's fork.
  PACKAGE = Cutter::WinGet::Identifier.new("Acme.Invoice")
  FOLDER = "manifests/a/Acme/Invoice"
  THERE = "/repos/microsoft/winget-pkgs"
  FORK = "/repos/acme-bot/winget-pkgs"
  REFS = "#{FORK}/git/refs".freeze
  MAIN = "cutter/Acme.Invoice"
  ADDRESS = "https://github.com/microsoft/winget-pkgs/pull/7"
  DIGEST = "sha256:#{Digest::SHA256.hexdigest(WinGetFiles::BYTES)}".freeze
  PULL = { "number" => 7, "html_url" => ADDRESS }.freeze
  ABOUT = { address: "https://github.com/acme/invoice", description: "Prints invoices", license: "MIT" }.freeze
  MANIFEST = lambda do |version|
    "PackageVersion: #{version}\nInstallerUrl: https://github.com/acme/invoice/releases/download/v#{version}/" \
      "invoice-x64-mingw-ucrt.zip\nInstallerSha256: #{'0F' * 32}\n"
  end

  def setup
    super
    published
    requested(MAIN)
    offering(MAIN)
  end

  private

  def published(*versions)
    stand_in.on("GET #{THERE}/contents/#{FOLDER}?ref=master",
                [{ "type" => "file", "name" => ".validation" },
                 *[*versions, "1.0"].map { { "type" => "dir", "name" => it } }])
    versions.each do |version|
      path = "#{FOLDER}/#{version}/Acme.Invoice.installer.yaml"
      stand_in.on("GET #{THERE}/contents/#{FOLDER}/#{version}?ref=master", [{ "path" => path }])
      stand_in.raw("GET #{THERE}/contents/#{path}?ref=master", MANIFEST.call(version))
    end
  end

  def requested(branch, version = nil)
    path = "#{FOLDER}/#{version}/Acme.Invoice.installer.yaml"
    query = URI.encode_www_form(state: "open", base: "master", head: "acme-bot:#{branch}")
    stand_in.on("GET #{THERE}/pulls?#{query}", version ? [PULL] : [])
    stand_in.on("GET #{THERE}/pulls/7/files?per_page=100", [{ "filename" => path }])
    stand_in.raw("GET #{FORK}/contents/#{path}?#{URI.encode_www_form(ref: branch)}",
                 "Moniker: reviewed\n#{MANIFEST.call(version)}")
  end

  def offering(branch, tip = nil)
    { "GET #{FORK}/git/ref/heads/master" => { "object" => { "sha" => "base" } },
      "GET #{FORK}/git/commits/base" => { "tree" => { "sha" => "roots" } },
      "POST #{FORK}/git/trees" => { "sha" => "grown" }, "POST #{FORK}/git/commits" => { "sha" => "made" },
      "POST #{REFS}" => {}, "PATCH #{REFS}/heads/#{branch}" => {}, "POST #{THERE}/pulls" => PULL,
      "PATCH #{THERE}/pulls/7" => {} }.each { |line, body| stand_in.on(line, body) }
    stand_in.on("GET #{FORK}/git/ref/heads/#{branch}", { "object" => { "sha" => tip } }, tip ? 200 : 404)
  end

  def propose(version, check: "exit")
    assets = WinGetFiles.assets("invoice-x64-mingw-ucrt.zip", tag: "v#{version}", digest: DIGEST)
    candidate = Cutter::WinGet::Candidate.new(Cutter::Version.parse(version), assets, WinGetFiles.contents,
                                              -> { ABOUT })
    proposal(check).make(candidate)
  end

  def proposal(check)
    Cutter::WinGet::Proposal.new(PACKAGE, Cutter::WinGet::Community.new(connection),
                                 Cutter::WinGet::Fork.new(connection, "acme-bot"),
                                 Cutter::WinGet::Check.new([RbConfig.ruby, "-e", check], log))
  end

  def writes = stand_in.requests.reject { it.verb == "GET" }.map(&:line)

  def sent(line) = stand_in.requests.find { it.line == line }.json
end
