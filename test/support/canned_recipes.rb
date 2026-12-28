# frozen_string_literal: true

require "support/canned_app"

module CannedRecipes
  def self.answer(stand_in, kind)
    # What GitHub has of acme/invoice, its release v1.3.0, and the repository with
    # its recipes, for a kind of run that says which recipes and which repository.
    known(kind).each { |path, said| stand_in.on("GET /repos/acme#{path}", said) }
    stand_in.on("GET /repos/#{kind.repository}/installation", { "id" => 42 })
    stand_in.on(CannedApp::TOKENS, { "token" => CannedApp::TOKEN }, 201)
  end

  def self.known(kind)
    assets = kind.recipes::FILES.map { { "name" => it, "url" => "", "digest" => "sha256:#{'e' * 64}" } }
    { "/invoice/releases/tags/v1.3.0" => { "assets" => assets },
      "/#{File.basename(kind.repository)}" => { "default_branch" => "trunk" },
      "/invoice/releases?per_page=100" => [{ "tag_name" => "v1.3.0", "published_at" => "now" }],
      "/invoice" => { "full_name" => "a/b" } }
  end
end
