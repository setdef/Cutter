# frozen_string_literal: true

require "json"
require "cutter/npm_account/account"
require "cutter/npm_account/publishers"
require "cutter/npm_account/trust_list"
require "support/fake_shell"

class NpmPublishersTestCase < Minitest::Test
  OURS = { "id" => "u1", "type" => "github", "file" => "ci.yml", "repository" => "acme/invoice",
           "permissions" => ["createPackage"] }.freeze
  Workflow = Data.define(:to_a, :options)
  WORKFLOW = Workflow.new(["acme/invoice", "ci.yml", ""], ["--repository", "acme/invoice", "--file", "ci.yml"])
  Registry = Data.define(:publishers_used) do
    def publishers(_package) = publishers_used
  end
  # Nothing to forget: no test here has a code.
  Home = Data.define do
    def forget = nil
  end

  def initialize(name)
    super
    @pauses = []
  end

  private

  attr_reader :pauses

  def list(*publishers) = publishers.map { JSON.pretty_generate(it) }.join("\n\n")

  def settled(lists, used: [], **answers)
    shell = FakeShell.new({ "trust list" => lists, **answers }).at("https://npm", Home.new)
    [publishers(shell, used).settle("invoice"), shell.asked]
  end

  def publishers(shell, used)
    account = Cutter::NpmAccount::Account.new(shell, nil)
    list = Cutter::NpmAccount::TrustList.new(account, WORKFLOW.to_a, Registry.new(used), patience:)
    Cutter::NpmAccount::Publishers.new(account, WORKFLOW, list)
  end

  def patience
    list = Cutter::NpmAccount::TrustList
    Cutter::Patience.new(list::LOOKS, list::PAUSE, wait: ->(seconds) { @pauses << seconds })
  end
end
