# frozen_string_literal: true

require_relative "build_version"

module Cutter
  class CutVersions < BuildVersion
    def tell(cut, tags)
      return none("#{short} has nothing to release, so there is nothing to build.") unless cut

      step.output(**Step::UNNAMED, **sole(tags), commit: cut, versions: versions(tags))
      step.summarize(said(cut, tags))
      tags
    end

    private

    def sole(tags) = tags.one? ? tags.fetch(0).then { { version: it.version, tag: it } } : {}

    def said(cut, tags)
      names = tags.join(", ")
      return "Build #{cut[0, 7]}, which is #{short} with #{names} written into its version files." if cut != commit

      tags.empty? ? "Build #{short} as it is." : "Build #{short}, whose version files state #{names}."
    end
  end
end
