# frozen_string_literal: true

require "json"
require "support/fake_shell"

module NpmAnswers
  Npm = Data.define(:shell) do
    def new(url, home, _log) = shell.at(url, home)
  end
  # What npm trust list writes for the publisher that the command makes.
  LISTED = JSON.pretty_generate({ "id" => "u1", "type" => "github", "file" => "ci.yml", "repository" => "acme/invoice",
                                  "environment" => "npm", "permissions" => ["createPackage"] })

  private

  def shell = @shell ||= npm_says({})

  def asked = shell.asked

  def npm_says(answers)
    @shell = FakeShell.new({ "trust list" => ["", LISTED], **answers })
  end

  def npm_has(packages) = packages.each { |name, version| has("/#{name.sub('/', '%2f')}", version) }

  def has(path, version)
    # nil stands for a package that npm doesn't have.
    stand_in.on("GET #{path}/latest", { "version" => version }.compact, version ? 200 : 404)
    stand_in.on("GET #{path}?write=true", { "versions" => {} })
  end
end
