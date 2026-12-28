# frozen_string_literal: true

require "stringio"
require "cutter/command_line/connect"
require "cutter/command_line/program"
require "cutter/recipes_account/channel"
require "cutter/recipes_account/homebrew"
require "support/connected_owner"
require "support/keyboard"
require "support/tagged_repository"

class ConnectRecipesTestCase < Minitest::Test
  WORKFLOW = ".github/workflows/ci.yml"
  JOB = <<~YAML
    on: push
    jobs:
      homebrew:
        uses: setdef/Cutter/.github/workflows/homebrew.yml@v2.6.0
        with:
          releases: x
          app-id: ${{ vars.CUTTER_APP_ID }}
          app-environment: cutter
        secrets:
          app-private-key: ${{ secrets.CUTTER_APP_PRIVATE_KEY }}
  YAML

  CHANNEL = "homebrew"
  KIND = Cutter::RecipesAccount::HOMEBREW
  REPOSITORY = "acme/homebrew-tap"

  def initialize(name)
    super
    @owner = ConnectedOwner.new(self.class::REPOSITORY)
  end

  def setup = owner.fill

  def teardown = owner.leave

  private

  # The last run's exit status, standard output, and standard error.
  attr_reader :owner, :status, :out, :err

  def github = owner.github

  def hub = owner.hub

  def connect(*words, answer: "y\n", files: {})
    TaggedRepository.open({ WORKFLOW => self.class::JOB, **files }, []) do |root|
      system("git", "-C", root, "remote", "add", "origin", "https://github.com/acme/invoice.git", exception: true)
      run_in(root, words, answer)
    end
  end

  def run_in(root, words, answer)
    wrote = Array.new(2) { StringIO.new }
    program = Cutter::CommandLine::Program.new({}, *wrote, Keyboard.new(answer), commands:)
    @status = program.run(["connect", self.class::CHANNEL, "-C", root, *words])
    @out, @err = wrote.map(&:string)
  end

  def commands
    kind = self.class
    channel = Cutter::RecipesAccount::Channel.new(kind::KIND, **owner.places)
    { "connect" => Cutter::CommandLine::Connect.new({ kind::CHANNEL => channel }) }
  end
end
