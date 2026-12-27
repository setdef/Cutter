# frozen_string_literal: true

require "digest"
require "uri"
require "support/winget_files"

class WinGetAnswers
  # The paths on GitHub of Microsoft's repository, and of an account's fork.
  THERE = "/repos/microsoft/winget-pkgs"
  FORK = "/repos/acme-bot/winget-pkgs"
  FOLDER = "manifests/a/Acme/Invoice"
  PULL = { "number" => 7, "html_url" => "https://github.com/microsoft/winget-pkgs/pull/7" }.freeze
  # What answers each write, whatever it is of.
  WRITES = { "POST #{FORK}/git/trees" => { "sha" => "grown" }, "POST #{FORK}/git/commits" => { "sha" => "made" },
             "POST #{FORK}/git/refs" => {}, "POST #{THERE}/pulls" => PULL, "PATCH #{THERE}/pulls/7" => {},
             "GET #{FORK}/git/ref/heads/master" => { "object" => { "sha" => "base" } },
             "GET #{FORK}/git/commits/base" => { "tree" => { "sha" => "roots" } } }.freeze

  def self.head(branch, state) = URI.encode_www_form(state:, base: "master", head: "acme-bot:#{branch}")

  def self.manifest(version)
    "PackageVersion: #{version}\nInstallerUrl: https://github.com/acme/invoice/releases/download/v#{version}/" \
      "invoice-x64-mingw-ucrt.zip\nInstallerSha256: #{'0F' * 32}\n"
  end

  def initialize(stand_in)
    @stand_in = stand_in
  end

  def ready(*versions, branch: "cutter/Acme.Invoice")
    # Nothing is there yet but these versions, and the account may write.
    owned
    published(*versions)
    unrequested(branch)
    writable(branch)
  end

  def owned(account = "acme-bot") = @stand_in.on("GET /user", { "login" => account })

  def published(*versions)
    # Microsoft's repository keeps a file of its bot's beside the versions.
    folders = [*versions, "1.0"].map { { "type" => "dir", "name" => it } }
    @stand_in.on("GET #{THERE}/contents/#{FOLDER}?ref=master",
                 [{ "type" => "file", "name" => ".validation" }, *folders])
    versions.each { shelve(it) }
  end

  def requested(branch, version, *labels)
    path = "#{FOLDER}/#{version}/Acme.Invoice.installer.yaml"
    asked(branch, PULL.merge("labels" => labels.map { { "name" => it } }))
    @stand_in.on("GET #{THERE}/pulls/7/files?per_page=100", [{ "filename" => path }])
    pushed(branch, path, "Moniker: reviewed\n#{WinGetAnswers.manifest(version)}")
  end

  def asked(branch, *pulls)
    { "open" => pulls.reject { it["state"] == "closed" }, "all" => pulls }.each do |state, found|
      @stand_in.on("GET #{THERE}/pulls?#{WinGetAnswers.head(branch, state)}", found)
    end
  end

  def pushed(branch, path, text)
    @stand_in.raw("GET #{FORK}/contents/#{path}?#{URI.encode_www_form(ref: branch)}", text)
    @stand_in.on("GET #{FORK}/git/ref/heads/#{branch}", { "object" => { "sha" => "tip" } })
  end

  def unrequested(branch)
    asked(branch)
    @stand_in.on("GET #{FORK}/git/ref/heads/#{branch}", {}, 404)
  end

  def writable(branch)
    { **WRITES, "PATCH #{FORK}/git/refs/heads/#{branch}" => {} }.each { |line, body| @stand_in.on(line, body) }
  end

  private

  def shelve(version)
    path = "#{FOLDER}/#{version}/Acme.Invoice.installer.yaml"
    @stand_in.on("GET #{THERE}/contents/#{FOLDER}/#{version}?ref=master", [{ "path" => path }])
    @stand_in.raw("GET #{THERE}/contents/#{path}?ref=master", WinGetAnswers.manifest(version))
  end
end
