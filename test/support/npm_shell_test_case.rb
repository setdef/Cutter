# frozen_string_literal: true

require "stringio"
require "tmpdir"
require "cutter/npm_account/shell"
require "support/npm_script"

class NpmShellTestCase < Minitest::Test
  URL = "https://registry.npmjs.org"

  # A home whose variables put a stand-in for npm first on the search path. It
  # adds to `kept` when it has to keep a login.
  Home = Data.define(:folder, :search_path, :kept) do
    def variables = { "PATH" => search_path }

    def keep_login = kept << "login"
  end

  def initialize(name)
    super
    @log = StringIO.new
    @kept = []
  end

  private

  attr_reader :log, :kept, :wait

  def with_npm(**answer)
    # The words that npm got from what the block did.
    Dir.mktmpdir do |folder|
      npm = NpmScript.new(folder, **answer)
      yield Cutter::NpmAccount::Shell.new(URL, Home.new(folder, npm.search_path, kept), log)
      @wait = npm.wait
      npm.asked.drop(1)
    end
  end
end
