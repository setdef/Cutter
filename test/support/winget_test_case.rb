# frozen_string_literal: true

require "rbconfig"
require "cutter/winget/about"
require "cutter/winget/candidate"
require "cutter/winget/check"
require "cutter/winget/identifier"
require "cutter/winget/proposal"
require "support/client_test_case"
require "support/winget_answers"
require "support/winget_files"

class WinGetTestCase < ClientTestCase
  MAIN = "cutter/Acme.Invoice"
  ADDRESS = WinGetAnswers::PULL.fetch("html_url")
  ABOUT = Cutter::WinGet::About.new("https://github.com/acme/invoice", "Prints invoices", "MIT")

  CANDIDATE = lambda do |version, assets|
    Cutter::WinGet::Candidate.new(Cutter::Version.parse(version), assets, WinGetFiles.contents, -> { ABOUT })
  end
  PROPOSAL = lambda do |connection, check|
    Cutter::WinGet::Proposal.new(Cutter::WinGet::Identifier.new("Acme.Invoice"),
                                 Cutter::WinGet::Community.new(connection),
                                 Cutter::WinGet::Fork.new(connection, "acme-bot"), check)
  end

  def initialize(name)
    super
    @github = WinGetAnswers.new(stand_in)
  end

  def setup
    super
    github.published
    github.unrequested(MAIN)
    github.writable(MAIN)
  end

  private

  attr_reader :github

  def propose(version, check: "exit")
    assets = WinGetFiles.assets("invoice-x64-mingw-ucrt.zip", tag: "v#{version}", digest: "sha256:#{WinGetFiles::DIGEST}")
    proposal(check).make(CANDIDATE.call(version, assets))
  end

  def proposal(check = "exit") = PROPOSAL.call(connection, Cutter::WinGet::Check.new([RbConfig.ruby, "-e", check], log))

  def writes = stand_in.requests.reject { it.verb == "GET" }.map(&:line)

  def sent(line) = stand_in.requests.find { it.line == "POST #{line}" }.json

  def asked = sent("#{WinGetAnswers::THERE}/pulls")

  def grown = sent("#{WinGetAnswers::FORK}/git/trees")
end
