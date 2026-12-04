# frozen_string_literal: true

class SpyGit
  # Records each git command a test's code runs, and runs none.
  Command = Data.define(:arguments, :config)

  attr_reader :commands

  def initialize = @commands = []

  def run(arguments, config: []) = @commands << Command.new(arguments, config)

  def try(arguments, config: [])
    run(arguments, config:)
    ["", true, ""]
  end
end
