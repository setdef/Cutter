# frozen_string_literal: true

module AccentedPage
  # A page and the settings that describe its versions, with characters
  # outside ASCII around each version and in the rest of the page.
  PATH = "docs/réglages.md"
  SETTINGS = <<~YAML.freeze
    version-files:
      - {path: #{PATH}, below: "## Réglages", before: "Dernière — « ", after: " » é"}
      - {paths: "docs/*.md", before: "épinglé — v", after: " « ici »"}
  YAML

  def self.at(version)
    <<~MARKDOWN
      # Été

      ## Réglages — à jour

      Dernière — « #{version} » é

      épinglé — v#{version} « ici », épinglé — v0.1.0 « ici »
    MARKDOWN
  end
end
