# frozen_string_literal: true

require "support/canned_release"
require "support/invoice_changelog"
require "support/invoice_repository"

module CannedTrunk
  # acme/invoice on GitHub, whose newest release is v0.3.2, and whose trunk has
  # a commit with something new.
  SETTINGS = "version-files: [{path: VERSION, before: \"\", after: \"\"}]\n" \
             "record-command: 'env > leaked.txt; echo \"$CUTTER_VERSION\" > page.txt'\n"
  FILES = { "CHANGELOG.md" => InvoiceChangelog::TAGGED, "VERSION" => "0.3.2\n",
            ".config/cutter.yml" => SETTINGS }.freeze
  RELEASED = InvoiceRepository::RELEASED

  def self.answer(stand_in, tip)
    canned = CannedRelease.new(stand_in)
    canned.tags_and_changelogs({ tags: { "v0.3.2" => RELEASED }, files: texts(tip) })
    canned.compare(RELEASED, tip)
    answers(tip).each { |path, said| stand_in.on("GET #{CannedRelease::REPO}/#{path}", said) }
  end

  def self.texts(tip)
    FILES.transform_keys { [it, tip] }.merge(["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED)
  end

  def self.answers(tip)
    { "compare/#{tip}...trunk?per_page=1" => { status: "identical" },
      "releases/tags/v0.3.2" => { id: 4 },
      # Cutter has made no commit there yet.
      "commits?" => [],
      "actions/workflows/release.yml/runs?branch=trunk&per_page=30&event=push" => { workflow_runs: [] },
      "actions/workflows/release.yml/runs?branch=trunk&per_page=30&event=workflow_dispatch" => { workflow_runs: [] },
      "issues?state=open&labels=cutter&per_page=100" => [] }
  end
end
