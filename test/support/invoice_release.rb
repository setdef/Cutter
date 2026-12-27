# frozen_string_literal: true

require "cutter/github/release_file"
require "cutter/recipes/published_tag"
require "cutter/recipes/release"

module InvoiceRelease
  def self.of(tag, *names, repository: "acme/invoice")
    # GitHub lists the files with a hash of their place in the list: zeros for
    # the first, ones for the second.
    files = names.each_with_index.map do |name, place|
      Cutter::GitHub::ReleaseFile.new(name, name, "sha256:#{hash_of(place)}")
    end
    Cutter::Recipes::Release.new(repository, Cutter::Recipes::PublishedTag.new(tag[%r{\A.*/}].to_s, tag), files)
  end

  def self.hash_of(place) = place.to_s * 64
end
